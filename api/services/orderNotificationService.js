const productRepository = require("../repositories/productRepository");
const notificationRepository = require("../repositories/notificationRepository");
const { createActivity } = require("./activityService");

const SYSTEM_ADMIN_DEFAULT_ID = "0ed7e4a4-7abe-457b-b840-69008542dae7";

/**
 * For single or multi-product orders, identifies each product's responsible Admin
 * based on product.postedbyuserid and alerts each Admin exclusively about their products.
 */
const notifyAdminsForOrder = async (order, cartItems = [], customerInfo = {}, io = null) => {
  try {
    if (!Array.isArray(cartItems) || cartItems.length === 0) {
      return;
    }

    const adminProductMap = new Map(); // adminId -> Array of items

    for (const item of cartItems) {
      const rawProductId =
        item.productId ||
        item.product_id ||
        item.product?._id ||
        item.product?.id ||
        item._id ||
        item.id;

      let adminId = SYSTEM_ADMIN_DEFAULT_ID;
      let productTitle = item.title || item.product?.title || item.name || "Product";

      if (rawProductId) {
        try {
          const product = await productRepository.findById(rawProductId);
          if (product) {
            adminId = String(product.postedbyuserid || SYSTEM_ADMIN_DEFAULT_ID);
            productTitle = product.title || productTitle;
          }
        } catch (e) {
          console.error("Error looking up product publisher for order notification:", e.message);
        }
      }

      if (!adminProductMap.has(adminId)) {
        adminProductMap.set(adminId, []);
      }
      adminProductMap.get(adminId).push({
        productId: rawProductId,
        title: productTitle,
        quantity: item.quantity || item.count || 1,
        price: item.price || 0,
      });
    }

    const customerName =
      `${customerInfo.first_name || ""} ${customerInfo.last_name || ""}`.trim() ||
      customerInfo.email ||
      "Customer";
    const orderId = order._id || order.id;
    const txRef = order.tx_ref || order.txRef || orderId;

    for (const [adminId, products] of adminProductMap.entries()) {
      const titles = products.map((p) => `${p.title} (x${p.quantity})`).join(", ");
      const notifMsg = `New order #${txRef} received for your product(s): ${titles}`;

      // In-app database notification
      await notificationRepository
        .create({
          user_id: adminId,
          message: notifMsg,
          order_id: orderId,
        })
        .catch((err) => console.error("Notification creation error:", err.message));

      // Audit activity log
      await createActivity({
        action: "Order Received for Admin Products",
        user: adminId,
        resource: "Order",
        resourceId: orderId,
        details: {
          orderId,
          txRef,
          customerName,
          customerPhone: customerInfo.phone_number || "",
          products,
        },
      }).catch((err) => console.error("Activity log error:", err.message));

      // Real-time socket event
      if (io) {
        io.to(`user_${adminId}`).emit("new_order_assigned", {
          orderId,
          txRef,
          customerName,
          products,
          timestamp: new Date().toISOString(),
        });
      }
    }
  } catch (error) {
    console.error("Failed to notify admins for multi-product order:", error);
  }
};

module.exports = {
  notifyAdminsForOrder,
};

