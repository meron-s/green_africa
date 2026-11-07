const db = require('../configure/wubFashionDB');

async function approveProducts() {
  try {
    const res = await db.query("UPDATE products SET product_approved = 'approved' WHERE product_approved != 'approved'");
    console.log('Successfully approved products. Count:', res.rowCount);
    process.exit(0);
  } catch (err) {
    console.error('Error approving products:', err);
    process.exit(1);
  }
}

approveProducts();
