const axios = require('axios');

const BASE_URL = 'http://localhost:4000/api/';

async function testSuperAdmin() {
  console.log('--- Testing SuperAdmin & Data Connection ---');
  try {
    // 1. Login as SuperAdmin
    console.log('1. Logging in as SuperAdmin (superadmin@gmail.com)...');
    const loginRes = await axios.post(`${BASE_URL}user/login`, {
      email: 'superadmin@gmail.com',
      password: '12345678',
    });
    console.log('✅ SuperAdmin login status:', loginRes.status, 'Role:', loginRes.data.role);
    const token = loginRes.data.token;
    const authHeaders = {
      headers: {
        Authorization: `Bearer ${token}`,
        Accept: 'application/json',
      },
    };

    // 2. Fetch User Counts
    console.log('2. Fetching User Counts (/user/userCounts)...');
    const countRes = await axios.get(`${BASE_URL}user/userCounts`, authHeaders);
    console.log('✅ User counts:', countRes.data);

    // 3. Fetch All Users
    console.log('3. Fetching All Users (/user/all-users)...');
    const usersRes = await axios.get(`${BASE_URL}user/all-users`, authHeaders);
    console.log('✅ Users count:', usersRes.data.length);

    // 4. Fetch Products
    console.log('4. Fetching Products (/product/)...');
    const productsRes = await axios.get(`${BASE_URL}product/`);
    console.log('✅ Products count:', Array.isArray(productsRes.data) ? productsRes.data.length : 'empty');

    // 5. Fetch Recent Products (SuperAdmin: /product/recent)
    console.log('5. Fetching Recent Products (/product/recent)...');
    const recentRes = await axios.get(`${BASE_URL}product/recent`);
    console.log('✅ Recent products status:', recentRes.status, 'items:', recentRes.data?.data?.length || 0);

    // 6. Fetch Category Counts (SuperAdmin: /product/MerchantdashBoard)
    console.log('6. Fetching Category Counts (/product/MerchantdashBoard)...');
    const catRes = await axios.get(`${BASE_URL}product/MerchantdashBoard`);
    console.log('✅ Category counts:', catRes.data?.data);

    // 7. Fetch Orders
    console.log('7. Fetching Orders (/user/getallorders)...');
    const ordersRes = await axios.get(`${BASE_URL}user/getallorders`, authHeaders);
    console.log('✅ Orders status:', ordersRes.status, 'count:', ordersRes.data?.orders?.length || (Array.isArray(ordersRes.data) ? ordersRes.data.length : 0));

    // 8. Fetch Monthly & Yearly stats
    console.log('8. Fetching Monthly Order Income (/user/getMonthWiseOrderIncome)...');
    const monthlyRes = await axios.get(`${BASE_URL}user/getMonthWiseOrderIncome`, authHeaders);
    console.log('✅ Monthly stats:', monthlyRes.data);

    console.log('\n🎉 ALL SUPERADMIN AND DASHBOARD ENDPOINTS ARE WORKING PERFECTLY!');
  } catch (error) {
    console.error('❌ Error during testing:', error.response?.data || error.message);
    process.exit(1);
  }
}

testSuperAdmin();
