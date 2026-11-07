#!/bin/bash

echo "🚀 Starting Performance Optimization Setup..."
echo ""

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "📦 Installing Node.js dependencies..."
    npm install
    echo "✅ Dependencies installed"
else
    echo "✅ Dependencies already installed"
fi

echo ""
echo "🔧 Applying database indexes..."
node apply-indexes.js

echo ""
echo "🎉 Performance optimization complete!"
echo ""
echo "📈 Expected improvements:"
echo "   - API response time: 4s → 0.5-1s"
echo "   - Dashboard load: 4s → 0.5-1s"
echo "   - Mobile app: 6s → 1-1.5s"
echo ""
echo "🔄 Restart your API server to apply changes:"
echo "   npm run dev"
echo ""
echo "📚 See PERFORMANCE_OPTIMIZATION_GUIDE.md for details"
