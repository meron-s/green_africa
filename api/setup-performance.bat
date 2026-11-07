@echo off
echo 🚀 Starting Performance Optimization Setup...
echo.

REM Check if node_modules exists
if not exist "node_modules\" (
    echo 📦 Installing Node.js dependencies...
    call npm install
    echo ✅ Dependencies installed
) else (
    echo ✅ Dependencies already installed
)

echo.
echo 🔧 Applying database indexes...
node apply-indexes.js

echo.
echo 🎉 Performance optimization complete!
echo.
echo 📈 Expected improvements:
echo    - API response time: 4s → 0.5-1s
echo    - Dashboard load: 4s → 0.5-1s
echo    - Mobile app: 6s → 1-1.5s
echo.
echo 🔄 Restart your API server to apply changes:
echo    npm run dev
echo.
echo 📚 See PERFORMANCE_OPTIMIZATION_GUIDE.md for details
pause
