/**
 * Utility to clear all cached data and force fresh fetch from database
 * Use this when you suspect stale data or after database migrations
 */

export const clearAllCache = () => {
  try {
    // Clear localStorage
    const user = localStorage.getItem('user');
    localStorage.clear();
    if (user) {
      localStorage.setItem('user', user); // Preserve login
    }

    // Clear sessionStorage
    sessionStorage.clear();

    // Clear any Redux persist data
    if (window.localStorage) {
      Object.keys(window.localStorage).forEach(key => {
        if (key.startsWith('persist:') || key.startsWith('cache:')) {
          window.localStorage.removeItem(key);
        }
      });
    }

    console.log('✅ Cache cleared successfully');
    return true;
  } catch (error) {
    console.error('Failed to clear cache:', error);
    return false;
  }
};

export const clearProductCache = () => {
  try {
    // Clear only product-related cache
    if (window.localStorage) {
      Object.keys(window.localStorage).forEach(key => {
        if (key.includes('product') || key.includes('Product')) {
          window.localStorage.removeItem(key);
        }
      });
    }

    console.log('✅ Product cache cleared');
    return true;
  } catch (error) {
    console.error('Failed to clear product cache:', error);
    return false;
  }
};

export const forceRefreshPage = () => {
  window.location.reload(true); // Hard reload
};
