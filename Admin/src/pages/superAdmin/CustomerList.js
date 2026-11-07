// AdminPage.js


// MerchantPage.js


// CustomerPage.js
import React from 'react';
import UserList from './UserList';

const CustomerPage = () => (
  <div>
    <h2>Customer Management</h2>
    <UserList role="customer" />
  </div>
);

export default CustomerPage;
