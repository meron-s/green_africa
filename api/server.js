const path = require("path");
require("dotenv").config({ path: path.join(__dirname, ".env") });
const bodyParser = require("body-parser");
const express = require('express');
const app = express();
const connectDB = require('./configure/wubFashionDB');
const cors = require('cors');
const { corsOptions, allowedOrigins } = require('./configure/cors');
const cookieParser = require('cookie-parser');
const multer = require("multer");
const fs = require('fs');
const morgan = require("morgan"); // Optional: For logging
const UserRouter = require('./routes/userRoutes');
const ProductRouter = require('./routes/productRoutes');
const BlogRouter = require("./routes/blogRoutes");
const blogcategoryRouter = require("./routes/blogCategoryRoutes");
const ProductCategoryRouter = require("./routes/ProductCategoryRoutes");
const ProductSubcategoryRouter = require("./routes/productSubcategoryRoutes");
const BlogSubcategoryRouter = require("./routes/BlogSubcategoryRoutes");
const couponRouter = require("./routes/CouponRoutes");
const FqaRouter = require("./routes/FqaRoutes");
const UploadRouter = require("./routes/uploadRoute");
const NotificationRouter = require("./routes/notificationRoutes");
const PaymentRouter = require("./routes/paymentRoutes");
const cartRoutes = require("./routes/cartRoutes");
const wishlistRoutes = require('./routes/wishlistRoutes');

//new
const PromotionRoute = require("./routes/promotionRoutes");
const ReportIssue = require("./routes/ReportRoute");
const StoreRoute = require("./routes/storeRoute");
const ActivityRoute = require("./routes/ActivityRoutes");
const DocumentRoute = require("./routes/documentRouter")

const RegisterRoutes = require("./routes/registerRoutes");
const MessageRouter = require("./routes/messageRoutes");
const ConversationRoute = require("./routes/conversationRoutes");
const PackageRoute = require("./routes/packageRouter");
const ChatRoutes = require("./routes/chatroutes");

//const http = require("http");
//const { Server } = require("socket.io");


app.use(cors(corsOptions));
app.options('*', cors(corsOptions));

const PORT = process.env.PORT || 5000;

// Connect to PostgreSQL
connectDB();

// Optional: Use morgan for logging HTTP requests
app.use(morgan('combined'));




app.get("/", (req, res) => {
    res.send("👀 You weren't supposed to see this... but hey, welcome! this is eyob");
});



const compression = require("compression");
const { cacheMiddleware } = require("./middlewares/cacheMiddleware");
const etagMiddleware = require("./middlewares/etagMiddleware");
const paginationMiddleware = require("./middlewares/paginationMiddleware");

// Middleware
app.use(compression({
  level: 6, // Compression level (0-9)
  threshold: 1024, // Only compress responses larger than 1KB
  filter: (req, res) => {
    if (req.headers['x-no-compression']) {
      return false;
    }
    return compression.filter(req, res);
  }
}));
app.use(bodyParser.json({ limit: "50mb" }));
app.use(bodyParser.urlencoded({ extended: false, limit: "50mb" }));
app.use(cookieParser());

// Add ETag support for caching
app.use(etagMiddleware);

// Add pagination support
app.use(paginationMiddleware);

// API Routes
app.use("/api/user", UserRouter);
app.use('/api/product', ProductRouter);
app.use('/api/blog', BlogRouter);
app.use('/api/category', ProductCategoryRouter);
app.use('/api/subcategory', ProductSubcategoryRouter);
app.use('/api/upload', UploadRouter);
app.use("/api/blogcategory", blogcategoryRouter);
app.use("/api/blogSubcategory", BlogSubcategoryRouter);
app.use("/api/coupon", couponRouter);
app.use("/api/enquiry", FqaRouter);
app.use("/api/notifications", NotificationRouter);
app.use("/api/payment", PaymentRouter);
app.use("/api/cart", cartRoutes);
app.use('/api/wishlist', wishlistRoutes);


//new
app.use("/api/store", StoreRoute);
app.use("/api/promotion", PromotionRoute);
app.use("/api/report", ReportIssue);
app.use("/api/user", RegisterRoutes);
app.use("/api/activity", ActivityRoute);
app.use("/api/document", DocumentRoute);

app.use("/api/converstion", ConversationRoute);
app.use("/api/package", PackageRoute);
app.use("/api/message", MessageRouter);

// Chat system
app.use("/api/chat", ChatRoutes);


// Serve Static Files
const buildPath = path.join(__dirname, 'build');
app.use(express.static(buildPath));

// Ensure the upload directory exists
const uploadDir = path.join(__dirname, 'upload/images');
if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
}

// Multer configuration for file uploads
const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        cb(null, uploadDir);
    },
    filename: (req, file, cb) => {
        cb(null, `${file.fieldname}_${Date.now()}${path.extname(file.originalname)}`);
    }
});
const upload = multer({ storage: storage });

// Serve uploaded images
app.use('/images', express.static(uploadDir));

// Upload endpoint
app.post("/upload", upload.single('product'), (req, res) => {
    res.json({
        success: 1,
        image_url: `http://localhost:${PORT}/images/${req.file.filename}`
    });
});

// 404 Handler (should come after all other routes)
app.use((req, res, next) => {
    res.status(404).send({
        status: 'fail',
        message: `Not Found: ${req.originalUrl}`
    });
});

// Error Handler Middleware
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).send({ status: 'fail', message: err.message });
});

// Catch-all Route to Serve React's index.html for Client-Side Routing
app.get('*', (req, res) => {
    res.sendFile(path.join(buildPath, 'index.html'));
});

// Start the Server
const HOST = process.env.HOST || "0.0.0.0";
const server = app.listen(PORT, HOST, () => {
    console.log(`Server is running on ${HOST}:${PORT}`);
    console.log(
        "CORS CLIENT_URLS:",
        allowedOrigins.length ? allowedOrigins.join(", ") : "(none)"
    );
});

const io = require("socket.io")(server, {
    cors: corsOptions,
});

// Make io instance available to controllers
app.set('io', io);

// ============================================
// SOCKET.IO - REAL-TIME CHAT SYSTEM
// ============================================
const { initializeChatSocket } = require("./socket/chatSocket");
initializeChatSocket(io);
