/**
 * Redux Helper Functions for State Management
 * 
 * These helpers ensure that CRUD operations properly update the state arrays
 * so components re-render immediately after add/edit/delete operations.
 */

/**
 * Add item to beginning of array
 * @param {Array} array - Current state array
 * @param {Object} item - Item to add
 * @returns {Array} New array with item added
 */
export const addItemToArray = (array, item) => {
  if (!item) return array;
  const safeArray = Array.isArray(array) ? array : [];
  return [item, ...safeArray];
};

/**
 * Remove item from array by ID
 * @param {Array} array - Current state array
 * @param {string} itemId - ID of item to remove
 * @returns {Array} New array with item removed
 */
export const removeItemFromArray = (array, itemId) => {
  if (!itemId || !Array.isArray(array)) return array;
  const targetId = String(itemId).trim().toLowerCase();
  return array.filter(item => {
    const rawId = item?._id || item?.id;
    if (!rawId) return true;
    return String(rawId).trim().toLowerCase() !== targetId;
  });
};

/**
 * Update item in array by ID
 * @param {Array} array - Current state array
 * @param {Object} updatedItem - Updated item object
 * @returns {Array} New array with item updated
 */
export const updateItemInArray = (array, updatedItem) => {
  if (!updatedItem || !Array.isArray(array)) return array;
  const rawUpdatedId = updatedItem._id || updatedItem.id;
  if (!rawUpdatedId) return array;
  const targetId = String(rawUpdatedId).trim().toLowerCase();
  
  return array.map(item => {
    const rawId = item?._id || item?.id;
    if (!rawId) return item;
    return String(rawId).trim().toLowerCase() === targetId ? { ...item, ...updatedItem } : item;
  });
};

/**
 * Get ID from item (handles both _id and id)
 * @param {Object} item - Item object
 * @returns {string|null} ID or null
 */
export const getItemId = (item) => {
  if (!item) return null;
  return item._id || item.id || null;
};

/**
 * Log state change for debugging
 * @param {string} entity - Entity name (e.g., 'Product', 'Category')
 * @param {string} action - Action type (e.g., 'Added', 'Deleted', 'Updated')
 * @param {number} count - New count
 */
export const logStateChange = (entity, action, count) => {
  console.log(`[Redux] ${entity} ${action}, now has: ${count} items`);
};

/**
 * Standard fulfilled handler for CREATE operations
 * @param {Object} state - Redux state
 * @param {Object} action - Redux action
 * @param {string} arrayKey - Key of array in state (e.g., 'products', 'categories')
 * @param {string} createdKey - Key to store created item (e.g., 'createdProduct')
 * @param {string} entityName - Entity name for logging
 */
export const handleCreateFulfilled = (state, action, arrayKey, createdKey, entityName) => {
  state.isLoading = false;
  state.isError = false;
  state.isSuccess = true;
  state[createdKey] = action.payload;
  
  if (action.payload) {
    state[arrayKey] = addItemToArray(state[arrayKey], action.payload);
    logStateChange(entityName, 'Added', state[arrayKey].length);
  }
};

/**
 * Standard fulfilled handler for DELETE operations
 * @param {Object} state - Redux state
 * @param {Object} action - Redux action
 * @param {string} arrayKey - Key of array in state
 * @param {string} deletedKey - Key to store deleted item
 * @param {string} entityName - Entity name for logging
 */
export const handleDeleteFulfilled = (state, action, arrayKey, deletedKey, entityName) => {
  state.isLoading = false;
  state.isError = false;
  state.isSuccess = true;
  state[deletedKey] = action.payload;
  
  const deletedId = getItemId(action.payload) || action.meta?.arg || null;
  if (deletedId) {
    const beforeCount = state[arrayKey]?.length || 0;
    state[arrayKey] = removeItemFromArray(state[arrayKey], deletedId);
    const afterCount = state[arrayKey]?.length || 0;
    console.log(`[Redux] ${entityName} Deleted: ${beforeCount} → ${afterCount}`);
  }
};

/**
 * Standard fulfilled handler for UPDATE operations
 * @param {Object} state - Redux state
 * @param {Object} action - Redux action
 * @param {string} arrayKey - Key of array in state
 * @param {string} updatedKey - Key to store updated item
 * @param {string} entityName - Entity name for logging
 */
export const handleUpdateFulfilled = (state, action, arrayKey, updatedKey, entityName) => {
  state.isLoading = false;
  state.isError = false;
  state.isSuccess = true;
  state[updatedKey] = action.payload;
  
  if (action.payload) {
    state[arrayKey] = updateItemInArray(state[arrayKey], action.payload);
    logStateChange(entityName, 'Updated', state[arrayKey].length);
  }
};
