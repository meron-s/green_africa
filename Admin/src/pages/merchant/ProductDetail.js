import React, { useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import { useSelector } from "react-redux";
import { getProduct } from "../../features/product/productSlice";
import { Rate } from "antd";
import {
  FaBoxOpen,
  FaCheckCircle,
  FaStore,
  FaTag,
  FaTimesCircle,
} from "react-icons/fa";
import { PageSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";
import { getCategoryHeading, getCategoryFieldDefs } from "../../utils/categoryFields";

// A cute little component for info items
const InfoPill = ({ icon, label, value, className = "" }) => (
  <div className={`flex items-center gap-3 p-3 bg-white rounded-xl shadow-sm ${className}`}>
    <div className="text-xl text-pink-400">{icon}</div>
    <div>
      <p className="text-xs text-slate-500">{label}</p>
      <p className="font-semibold text-slate-700">{value}</p>
    </div>
  </div>
);

const ProductDetails = () => {
  const { id } = useParams();
  const product = useSelector((state) => state.product.detailsById?.[id]);
  const { isInitialLoading } = useCachedFetch(
    `product-detail:${id}`,
    getProduct,
    id,
    { enabled: Boolean(id), hasData: Boolean(product) }
  );

  // State for the interactive image gallery
  const [activeImage, setActiveImage] = useState("");

  // Set the first image as active when the product loads
  useEffect(() => {
    const firstImg =
      product?.images?.[0]?.secure_url ||
      product?.images?.[0]?.url ||
      product?.colors?.[0]?.images?.[0]?.secure_url ||
      "";
    if (firstImg) {
      setActiveImage(firstImg);
    }
  }, [product]);

  // Calculate average rating
  const averageRating = product?.reviews?.length
    ? product.reviews.reduce((sum, review) => sum + review.rating, 0) /
    product.reviews.length
    : 0;

  if (isInitialLoading || !product) return <PageSkeleton />;

  const allImages =
    product.images?.map((img) => img.secure_url || img.url) ||
    product.colors?.flatMap((color) => color.images.map((img) => img.secure_url)) ||
    [];

  return (
    <div className="min-h-screen p-4 bg-emerald-50/50 sm:p-8 font-sans">
      <div className="max-w-6xl mx-auto">
        <div className="grid grid-cols-1 gap-8 lg:grid-cols-5">

          {/* --- Left Column: Image Gallery --- */}
          <div className="lg:col-span-3">
            <div className="p-4 bg-white rounded-3xl shadow-lg shadow-emerald-200/50">
              <img
                src={activeImage}
                alt={product.title}
                className="w-full h-[450px] object-cover rounded-2xl transition-transform duration-300"
              />
              <div className="flex gap-3 mt-4 overflow-x-auto">
                {allImages.map((imgUrl, index) => (
                  <img
                    key={index}
                    src={imgUrl}
                    alt={`thumbnail ${index + 1}`}
                    onClick={() => setActiveImage(imgUrl)}
                    className={`w-20 h-20 object-cover rounded-lg cursor-pointer transition-all duration-200 hover:scale-105 ${activeImage === imgUrl
                        ? "ring-4 ring-emerald-500"
                        : "ring-2 ring-transparent"
                      }`}
                  />
                ))}
              </div>
            </div>
          </div>

          {/* --- Right Column: Product Info --- */}
          <div className="lg:col-span-2">
            <div className="flex flex-col h-full gap-5">
              {/* Title & Category */}
              <div className="p-6 bg-white rounded-2xl shadow-lg shadow-emerald-200/50">
                <span className="px-3 py-1 text-sm font-semibold tracking-wide text-emerald-800 uppercase bg-emerald-100 rounded-full">
                  {product.category}
                </span>
                <h1 className="mt-2 text-3xl font-bold text-slate-800">{product.title}</h1>
                <p className="mt-1 text-slate-500">{product.category} {product.subcategory && `> ${product.subcategory}`}</p>
                <div className="flex items-center gap-2 mt-3">
                  <Rate disabled allowHalf value={averageRating} style={{ color: '#10b981' }} />
                  <span className="font-semibold text-slate-600">{averageRating.toFixed(1)}</span>
                  <span className="text-sm text-slate-400">({product.reviews?.length || 0} reviews)</span>
                </div>
              </div>

              {/* Price */}
              <div className="p-6 bg-white rounded-2xl shadow-lg shadow-emerald-200/50">
                <p className="text-lg text-slate-500">Price</p>
                <div className="flex items-baseline gap-3 flex-wrap">
                  <span className="text-4xl font-extrabold text-emerald-700">ETB {product.price}</span>
                  <span className="text-sm font-semibold text-slate-500">/ per {product.unit || 'item'}</span>
                  {product.oldPrice && (
                    <span className="text-xl text-gray-400 line-through">ETB {product.oldPrice}</span>
                  )}
                </div>
                {product.oldPrice && product.oldPrice > product.price && (
                  <div className="px-2 py-1 mt-2 text-sm font-bold text-red-600 bg-red-100 rounded-md inline-block">
                    {Math.round(((product.oldPrice - product.price) / product.oldPrice) * 100)}% OFF
                  </div>
                )}
              </div>

              {/* Info Pills */}
              <div className="grid grid-cols-2 gap-4">
                <InfoPill icon={<FaBoxOpen />} label="Quantity" value={product.quantity} />
                <InfoPill icon={product.status === 'available' ? <FaCheckCircle /> : <FaTimesCircle />} label="Availability" value={product.status === 'available' ? 'In Stock' : 'Out of Stock'} className={product.status === 'available' ? 'text-green-500' : 'text-red-500'} />
                <InfoPill icon={<FaStore />} label="Store" value={product.store?.storeName || 'N/A'} />
              </div>
            </div>
          </div>
        </div>

        {/* --- Full Width Sections Below --- */}
        <div className="mt-10 space-y-8">
          {/* Category Specifications */}
          {(() => {
            let attrs = product.attributes;
            if (typeof attrs === "string") {
              try { attrs = JSON.parse(attrs); } catch (_) { attrs = {}; }
            }
            if (!attrs || typeof attrs !== "object" || Array.isArray(attrs)) {
              attrs = {};
            }
            const entries = Object.entries(attrs).filter(
              ([k, v]) => v && k !== "unit" && k !== "specs" && k !== "specifications" && k !== "ownership"
            );
            if (entries.length === 0) return null;
            return (
              <div className="p-8 bg-white rounded-2xl shadow-lg shadow-emerald-200/50">
                <h3 className="text-2xl font-bold text-slate-700 mb-4">
                  {getCategoryHeading(product.category)}
                </h3>
                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                  {entries.map(([k, v]) => {
                    const fieldDef = getCategoryFieldDefs(product.category).find((f) => f.key === k);
                    const label = fieldDef?.label || k.charAt(0).toUpperCase() + k.slice(1);
                    return (
                      <div key={k} className="p-3 bg-emerald-50/60 rounded-xl border border-emerald-100">
                        <span className="text-xs uppercase font-bold text-emerald-800 tracking-wider block mb-1">
                          {label}
                        </span>
                        <span className="text-sm font-semibold text-slate-800">
                          {String(v)}
                        </span>
                      </div>
                    );
                  })}
                </div>
              </div>
            );
          })()}

          {/* Description */}
          {product.description && (
            <div className="p-8 bg-white rounded-2xl shadow-lg shadow-pink-200/50">
              <h3 className="text-2xl font-bold text-slate-700 mb-4">Description</h3>
              <div
                className="prose prose-pink max-w-none"
                dangerouslySetInnerHTML={{ __html: product.description }}
              />
            </div>
          )}

          {/* Reviews */}
          <div className="p-8 bg-white rounded-2xl shadow-lg shadow-pink-200/50">
            <h3 className="text-2xl font-bold text-slate-700 mb-6">Customer Reviews</h3>
            {product.reviews?.length > 0 ? (
              <div className="space-y-6">
                {product.reviews.map((review, index) => (
                  <div key={index} className="flex gap-4 p-4 border-b border-slate-100 last:border-b-0">
                    <img src={`https://api.dicebear.com/7.x/adventurer/svg?seed=${review.name}`} alt="avatar" className="w-12 h-12 bg-pink-100 rounded-full" />
                    <div>
                      <p className="font-bold text-slate-800">{review.name}</p>
                      <Rate disabled defaultValue={review.rating} style={{ color: '#f472b6', fontSize: 16 }} className="mt-1" />
                      <p className="mt-2 text-slate-600">{review.comment}</p>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-center text-slate-500">No reviews yet. Be the first to leave one! 💖</p>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default ProductDetails;