import React from 'react';
import UserList from './UserList';

const AdminPage = () => (
  <div>
    <h2>Admin Management</h2>
    <UserList role="admin" />
  </div>
);

export default AdminPage;