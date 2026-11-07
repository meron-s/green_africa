import React from 'react';
import RoleBasedActivity from './RolaActivity';

const MerchantPage = () => (
  <div>
    <h2>Merchant Management</h2>
    {/* Pass role as a prop */}
    <RoleBasedActivity role="merchant" />
  </div>
);

export default MerchantPage;
