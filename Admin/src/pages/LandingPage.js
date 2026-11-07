import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import agriShopIcon from '../assets/agri-shop-icon.svg';
import AnimatedStat from '../components/AnimatedStat';
import ScrollReveal from '../components/ScrollReveal';
import MarqueeGallery from '../components/MarqueeGallery';

// Landing page imagery (Cloudinary CDN - f_auto,q_auto for optimal speed & next-gen formats)
const heroDealershipImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790006085/green_africa_landing/hero-dealership.jpg';
const catFertilizersImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790005922/green_africa_landing/cat-fertilizers.jpg';
const catCropProtectionImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790005894/green_africa_landing/cat-crop-protection.jpg';
const catSeedsImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790005989/green_africa_landing/cat-seeds.jpg';
const catMachineryImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790005978/green_africa_landing/cat-machinery.jpg';
const catLivestockImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790005953/green_africa_landing/cat-livestock.jpg';
const catToolsImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790006000/green_africa_landing/cat-tools.jpg';

const featChatImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790006012/green_africa_landing/feat-chat.jpg';
const featStorefrontImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790006065/green_africa_landing/feat-storefront.jpg';
const featMobileAppImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790006036/green_africa_landing/feat-mobile-app.jpg';
const featTechSpecsImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790006075/green_africa_landing/feat-tech-specs.jpg';
const featStockTrackingImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790006052/green_africa_landing/feat-stock-tracking.jpg';
const featDeliveryImg = 'https://res.cloudinary.com/udiar6as/image/upload/f_auto,q_auto/v1790006026/green_africa_landing/feat-delivery.jpg';

/* ═══════════════════════════════════════════════════════════════
   DATA
   ═══════════════════════════════════════════════════════════════ */

const STATS = [
  { target: 5000, suffix: '+', label: 'Verified Agro-Dealers', subtext: 'Certified input retailers & equipment suppliers' },
  { target: 100000, suffix: '+', label: 'Inputs & Farm Machinery', subtext: 'Quality seed varieties, nutrients & implements' },
  { target: 250000, suffix: '+', label: 'Connected Rural Farmers', subtext: 'Active smallholders & commercial growers' },
  { target: 500000, suffix: '+', label: 'Direct Trade Conversations', subtext: 'Instant in-app negotiations & finalized deals' },
];

const CATEGORIES = [
  { id: 'fertilizers', title: 'Bio-Fertilizers & Soil Regeneration', description: 'Enriched organic compost, balanced NPK blends, soluble bio-stimulants, and soil amendments for abundant harvests.', tag: 'Soil Vitality', image: catFertilizersImg },
  { id: 'crop-protection', title: 'Biological & Crop Defense Solutions', description: 'Targeted eco-friendly fungicides, selective herbicides, organic pest management, and natural foliar treatments.', tag: 'Plant Defense', image: catCropProtectionImg },
  { id: 'seeds', title: 'Certified Seeds & High-Yield Seedlings', description: 'Drought-tolerant hybrid grains, premium teff and maize varieties, high-germination vegetables, and nursery saplings.', tag: 'High Germination', image: catSeedsImg },
  { id: 'machinery', title: 'Mechanization & Solar Irrigation', description: 'Heavy and compact farm tractors, power tillers, automated grain planters, solar pumps, and efficient drip irrigation.', tag: 'Farm Mechanization', image: catMachineryImg },
  { id: 'livestock', title: 'Livestock Nutrition & Veterinary Care', description: 'Nutrient-rich poultry and dairy feeds, essential mineral supplements, veterinary medicine, and animal husbandry tools.', tag: 'Animal Wellness', image: catLivestockImg },
  { id: 'tools', title: 'Precision Field Hardware & Tools', description: 'Durable backpack pressure sprayers, ergonomic pruning shears, digital soil testing devices, and farm fencing hardware.', tag: 'Field Hardware', image: catToolsImg },
];

const FEATURES = [
  { id: 'in-app-chat', title: 'Instant Peer-to-Peer Mobile Chat', description: 'Farmers discovering your equipment and supplies on their phones can chat directly with your store team to verify specifications and agree on deals.', tag: 'Direct Deals', image: featChatImg },
  { id: 'multi-store', title: 'Branded Digital Agristore', description: 'Build a distinguished digital showroom for your dealership. Highlight brand credentials, technical spec sheets, and full inventory availability.', tag: 'Digital Presence', image: featStorefrontImg },
  { id: 'mobile-app', title: 'Seamless Mobile Marketplace Reach', description: 'Your tractors, irrigation setups, fertilizers, and seed lines are instantly searchable by hundreds of thousands of active farmers on mobile.', tag: 'Mobile Reach', image: featMobileAppImg },
];

const GALLERY_ITEMS = [
  { image: featTechSpecsImg, title: 'Certified Equipment Specs & Catalogs', caption: 'Clear machinery specifications, horsepower ratings, and field operation documentation.', tag: 'Engineering Specs' },
  { image: featStockTrackingImg, title: 'Verified Inventory & Stock Readiness', caption: 'Quality-tested seeds, soil nutrients, and tools stored and ready for prompt dispatch.', tag: 'Depot Availability' },
  { image: featDeliveryImg, title: 'Reliable Regional Transport & Logistics', caption: 'Safe scheduled freight and direct rural delivery for heavy machinery and bulk farm supplies.', tag: 'Rural Delivery' },
  { image: catMachineryImg, title: 'Modern Farm Mechanization', caption: 'Heavy tractors, tillers, and precision planters built for African terrains.', tag: 'Equipment' },
  { image: catSeedsImg, title: 'Premium Seed Varieties', caption: 'Drought-resistant hybrid grains and high-germination certified seedlings.', tag: 'Seeds' },
  { image: catFertilizersImg, title: 'Organic Soil Nutrients', caption: 'Bio-stimulants and enriched compost for sustainable farming yields.', tag: 'Nutrients' },
];

const STEPS = [
  { number: '01', title: 'Set Up Your Digital Storefront', description: 'Create your merchant account in minutes. Complete your store profile, showcase your regional branches, and verify your dealership.', tips: ['100% Free merchant registration', 'Custom store branding & contact coordinates', 'Instant access to dealer dashboard'] },
  { number: '02', title: 'Publish Equipment & Supply Catalogs', description: 'List your tractors, certified seeds, bio-nutrients, and implements with transparent pricing, technical details, and crisp photos.', tips: ['Multi-category agricultural organization', 'Upload technical specs and warranties', 'Dynamic pricing & live inventory controls'] },
  { number: '03', title: 'Negotiate & Fulfill Farmer Orders', description: 'Receive real-time chat inquiries from farmers on the mobile app, negotiate custom or bulk terms, and organize prompt delivery.', tips: ['Instant mobile chat notifications', 'Direct buyer interaction with zero middlemen', 'Streamlined order dispatch & tracking'] },
];

const PRICING = [
  { name: 'Local Agro-Retailer', price: 0, period: 'Free Forever', commission: '0% Commission', description: 'Tailored for neighborhood farm supply shops, seed retailers, and hardware distributors starting their digital presence.', cta: 'Register Store for Free', isPopular: false, features: ['Up to 50 active equipment & input listings', 'Direct 1-on-1 mobile chat with local growers', 'Mobile app product discoverability', 'Basic merchant dashboard & order management', 'Verified store profile & authenticity badge', 'Zero setup or monthly subscription fees'] },
  { name: 'Commercial Distributor', price: 0, period: 'Free Early Access', commission: '0% Commission', description: 'Engineered for machinery dealerships, agrochemical distributors, and certified seed breeders expanding regionally.', cta: 'Join Early Access Program', isPopular: true, features: ['Unlimited machinery, seed & input listings', 'Priority live chat routing with mobile buyers', 'Featured placement in farmer feed & category spotlights', 'Multi-warehouse inventory & batch tracking', 'Wholesale quotation & bulk tender tools', 'Dedicated dealer verification & priority assistance'] },
  { name: 'Agri-Enterprise & Cooperatives', price: 0, period: 'Free Community Access', commission: '0% Commission', description: 'Purpose-built for farmer unions, agricultural implement manufacturers, and nationwide input supply federations.', cta: 'Connect Your Enterprise', isPopular: false, features: ['Multi-branch dealership & cooperative storefronts', 'Fleet & freight dispatch coordination assistance', 'Dedicated agronomic advisory chat channels', 'Custom promotional banners on mobile app', 'Exportable regional demand & sales analytics', '24/7 dedicated merchant success manager'] },
];

/* ═══════════════════════════════════════════════════════════════
   ICONS (inline SVG — minimal footprint)
   ═══════════════════════════════════════════════════════════════ */
const CheckIcon = () => (
  <svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
    <path d="M13.3 4.3a1 1 0 010 1.4l-6 6a1 1 0 01-1.4 0l-3-3a1 1 0 111.4-1.4L6.6 9.6l5.3-5.3a1 1 0 011.4 0z" fill="currentColor"/>
  </svg>
);

const ArrowRight = ({ className = '' }) => (
  <svg className={className} width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
    <path d="M4.167 10h11.666M10.833 5l5 5-5 5" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"/>
  </svg>
);

const MenuIcon = () => (
  <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/>
  </svg>
);

const CloseIcon = () => (
  <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>
  </svg>
);

/* ═══════════════════════════════════════════════════════════════
   SECTION LABEL — Reusable badge
   ═══════════════════════════════════════════════════════════════ */
const SectionLabel = ({ children, dark = false }) => (
  <div className={`inline-flex items-center gap-2 px-4 py-1.5 rounded-full text-[11px] font-bold uppercase tracking-[0.15em] border ${dark ? 'bg-white/10 border-white/20 text-white/90' : 'bg-[#0B4A2D]/5 border-[#0B4A2D]/15 text-[#0B4A2D]'}`}>
    <span className={`w-1.5 h-1.5 rounded-full ${dark ? 'bg-[#2ECC71]' : 'bg-[#1B7A4A]'}`} style={{ animation: 'pulse-dot 2s ease-in-out infinite' }} />
    {children}
  </div>
);

/* ═══════════════════════════════════════════════════════════════
   MAIN COMPONENT
   ═══════════════════════════════════════════════════════════════ */
export default function LandingPage() {
  const navigate = useNavigate();
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [scrolled, setScrolled] = useState(false);

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 60);
    window.addEventListener('scroll', onScroll, { passive: true });
    return () => window.removeEventListener('scroll', onScroll);
  }, []);

  const navLinks = [
    { label: 'Categories', href: '#categories' },
    { label: 'How It Works', href: '#how-it-works' },
    { label: 'Features', href: '#features' },
    { label: 'Pricing', href: '#pricing' },
  ];

  return (
    <div className="min-h-screen bg-white text-[#0A0A0A] relative gaf-landing" style={{ fontFamily: "'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif" }}>

      {/* Google Fonts */}
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,400;0,500;0,600;0,700;0,800;0,900;1,400;1,700&family=Inter:wght@300;400;500;600;700;800;900&display=swap');

        .gaf-landing * { box-sizing: border-box; }
        .gaf-landing ::selection { background: #0B4A2D; color: #fff; }
        .font-display { font-family: 'Playfair Display', Georgia, 'Times New Roman', serif; }
        .font-body { font-family: 'Inter', -apple-system, sans-serif; }

        @keyframes pulse-dot {
          0%, 100% { opacity: 1; transform: scale(1); }
          50% { opacity: 0.5; transform: scale(1.4); }
        }

        @keyframes hero-float {
          0%, 100% { transform: translateY(0px); }
          50% { transform: translateY(-12px); }
        }

        @keyframes gradient-shift {
          0% { background-position: 0% 50%; }
          50% { background-position: 100% 50%; }
          100% { background-position: 0% 50%; }
        }

        .gaf-landing .glass-card {
          background: rgba(255, 255, 255, 0.75);
          backdrop-filter: blur(20px);
          -webkit-backdrop-filter: blur(20px);
          border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .gaf-landing .glass-card-dark {
          background: rgba(10, 10, 10, 0.65);
          backdrop-filter: blur(20px);
          -webkit-backdrop-filter: blur(20px);
          border: 1px solid rgba(255, 255, 255, 0.08);
        }

        .gaf-landing .hover-lift {
          transition: transform 0.35s cubic-bezier(0.25, 0.46, 0.45, 0.94), box-shadow 0.35s ease;
        }
        .gaf-landing .hover-lift:hover {
          transform: translateY(-6px);
          box-shadow: 0 20px 60px -10px rgba(0, 0, 0, 0.15);
        }

        .gaf-landing .timeline-connector {
          position: relative;
        }
        .gaf-landing .timeline-connector::after {
          content: '';
          position: absolute;
          top: 32px;
          right: -24px;
          width: 48px;
          height: 2px;
          background: linear-gradient(to right, #0B4A2D, transparent);
        }
        @media (max-width: 1023px) {
          .gaf-landing .timeline-connector::after { display: none; }
        }

        .gaf-landing .btn-primary {
          background: #0B4A2D;
          color: #fff;
          border: none;
          cursor: pointer;
          font-weight: 700;
          transition: all 0.3s cubic-bezier(0.25, 0.46, 0.45, 0.94);
        }
        .gaf-landing .btn-primary:hover {
          background: #0D5C38;
          transform: translateY(-2px);
          box-shadow: 0 8px 30px -5px rgba(11, 74, 45, 0.4);
        }

        .gaf-landing .btn-secondary {
          background: transparent;
          color: #0A0A0A;
          border: 1.5px solid #E8E8E8;
          cursor: pointer;
          font-weight: 600;
          transition: all 0.3s ease;
        }
        .gaf-landing .btn-secondary:hover {
          border-color: #0B4A2D;
          color: #0B4A2D;
          background: #E8F5EE;
        }

        .gaf-landing .text-gradient-green {
          background: linear-gradient(135deg, #0B4A2D 0%, #1B7A4A 50%, #2ECC71 100%);
          -webkit-background-clip: text;
          -webkit-text-fill-color: transparent;
          background-clip: text;
        }

        .gaf-landing .pricing-popular {
          background: #0A0A0A;
          color: #fff;
        }
        .gaf-landing .pricing-popular .pricing-feature-text { color: rgba(255,255,255,0.8); }
        .gaf-landing .pricing-popular .pricing-check { color: #2ECC71; }
        .gaf-landing .pricing-popular .pricing-desc { color: rgba(255,255,255,0.6); }
        .gaf-landing .pricing-popular .pricing-commission { background: rgba(46,204,113,0.15); color: #2ECC71; border-color: rgba(46,204,113,0.3); }
        .gaf-landing .pricing-popular .pricing-divider { border-color: rgba(255,255,255,0.1); }
        .gaf-landing .pricing-popular .pricing-cta {
          background: #fff;
          color: #0A0A0A;
        }
        .gaf-landing .pricing-popular .pricing-cta:hover {
          background: #E8F5EE;
          color: #0B4A2D;
        }
      `}</style>

      {/* ═══════════════════════════════════════════════════════════
         NAVBAR
         ═══════════════════════════════════════════════════════════ */}
      <header
        className="fixed top-0 left-0 right-0 z-50 transition-all duration-500"
        style={{
          background: scrolled ? 'rgba(255,255,255,0.92)' : 'transparent',
          backdropFilter: scrolled ? 'blur(20px)' : 'none',
          WebkitBackdropFilter: scrolled ? 'blur(20px)' : 'none',
          borderBottom: scrolled ? '1px solid rgba(0,0,0,0.06)' : '1px solid transparent',
          boxShadow: scrolled ? '0 1px 20px rgba(0,0,0,0.05)' : 'none',
        }}
      >
        <div className="max-w-[1320px] mx-auto px-5 sm:px-8 lg:px-12 h-[72px] flex items-center justify-between">
          {/* Brand */}
          <button onClick={() => navigate('/')} className="flex items-center gap-3 bg-transparent border-0 p-0 cursor-pointer group">
            <img src={agriShopIcon} alt="Green Africa Farm" className="w-10 h-10 sm:w-11 sm:h-11 object-contain rounded-xl transition-transform group-hover:scale-105" />
            <div className="text-left hidden sm:block">
              <span className={`text-lg font-bold tracking-tight font-display ${scrolled ? 'text-[#0A0A0A]' : 'text-white'} transition-colors duration-300`}>
                Green Africa <span className="text-[#1B7A4A]">Farm</span>
              </span>
            </div>
          </button>

          {/* Desktop Nav */}
          <nav className="hidden lg:flex items-center gap-8">
            {navLinks.map((link) => (
              <a
                key={link.label}
                href={link.href}
                className={`text-[13px] font-semibold uppercase tracking-[0.08em] transition-colors duration-300 no-underline ${scrolled ? 'text-[#6B6B6B] hover:text-[#0B4A2D]' : 'text-white/70 hover:text-white'}`}
              >
                {link.label}
              </a>
            ))}
          </nav>

          {/* Desktop CTA */}
          <div className="hidden md:flex items-center gap-3">
            <button
              onClick={() => navigate('/login')}
              className={`px-5 py-2.5 rounded-full text-[13px] font-bold transition-all duration-300 cursor-pointer border-0 ${scrolled ? 'btn-primary' : 'bg-white text-[#0A0A0A] hover:bg-white/90'}`}
              style={!scrolled ? { boxShadow: '0 4px 15px rgba(0,0,0,0.15)' } : {}}
            >
              Admin Portal
            </button>
          </div>

          {/* Mobile Toggle */}
          <button
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            className={`lg:hidden p-2 rounded-lg bg-transparent border-0 cursor-pointer transition-colors ${scrolled ? 'text-[#0A0A0A]' : 'text-white'}`}
            aria-label="Toggle navigation"
          >
            {mobileMenuOpen ? <CloseIcon /> : <MenuIcon />}
          </button>
        </div>

        {/* Mobile Menu */}
        {mobileMenuOpen && (
          <div className="lg:hidden bg-white border-t border-[#E8E8E8] shadow-xl">
            <div className="max-w-[1320px] mx-auto px-5 py-6 space-y-1">
              {navLinks.map((link) => (
                <a
                  key={link.label}
                  href={link.href}
                  onClick={() => setMobileMenuOpen(false)}
                  className="block py-3 px-4 text-base font-semibold text-[#0A0A0A] hover:bg-[#F5F5F5] rounded-xl transition-colors no-underline"
                >
                  {link.label}
                </a>
              ))}
              <div className="pt-4 border-t border-[#E8E8E8] mt-4 space-y-3">
                <button onClick={() => navigate('/login')} className="w-full py-3.5 text-base font-bold btn-primary rounded-full">
                  Admin Portal
                </button>
              </div>
            </div>
          </div>
        )}
      </header>

      {/* ═══════════════════════════════════════════════════════════
         HERO — Cinematic Full-Viewport
         ═══════════════════════════════════════════════════════════ */}
      <section className="relative min-h-[100vh] flex items-center overflow-hidden">
        {/* Background Image */}
        <div className="absolute inset-0">
          <img
            src={heroDealershipImg}
            alt="African agricultural marketplace"
            className="w-full h-full object-cover"
            style={{ objectPosition: 'center 30%' }}
          />
          {/* Gradient Overlays */}
          <div className="absolute inset-0" style={{
            background: 'linear-gradient(135deg, rgba(10,10,10,0.85) 0%, rgba(10,10,10,0.6) 40%, rgba(11,74,45,0.4) 100%)'
          }} />
          <div className="absolute inset-0" style={{
            background: 'linear-gradient(to top, rgba(10,10,10,0.95) 0%, transparent 45%)'
          }} />
        </div>

        {/* Content */}
        <div className="relative z-10 max-w-[1320px] mx-auto px-5 sm:px-8 lg:px-12 w-full pt-32 pb-40 lg:pb-48">
          <div className="max-w-3xl">
            <ScrollReveal delay={200} direction="up" distance={30}>
              <SectionLabel dark>Empowering African Agriculture</SectionLabel>
            </ScrollReveal>

            <ScrollReveal delay={400} direction="up" distance={40}>
              <h1 className="mt-6 mb-0 text-4xl sm:text-5xl md:text-6xl lg:text-7xl xl:text-[5.2rem] font-bold text-white leading-[1.08] tracking-tight font-display">
                Connecting Farm Suppliers &{' '}
                <span className="italic" style={{
                  background: 'linear-gradient(135deg, #2ECC71 0%, #1B7A4A 100%)',
                  WebkitBackgroundClip: 'text',
                  WebkitTextFillColor: 'transparent',
                  backgroundClip: 'text',
                }}>
                  Mechanization
                </span>{' '}
                to Growers
              </h1>
            </ScrollReveal>

            <ScrollReveal delay={600} direction="up" distance={30}>
              <p className="mt-6 text-base sm:text-lg md:text-xl text-white/65 max-w-xl leading-relaxed font-normal font-body">
                Expand your agricultural dealership online. Showcase high-yield seeds, bio-fertilizers, and robust machinery. Farmers discover your inventory on mobile and chat with you directly.
              </p>
            </ScrollReveal>

            <ScrollReveal delay={800} direction="up" distance={25}>
              <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-4 mt-10">
                <div className="px-7 py-4 rounded-full bg-white/10 backdrop-blur-sm border border-white/15 text-white text-sm sm:text-base font-semibold flex items-center justify-center gap-3">
                  <span className="w-2 h-2 rounded-full bg-[#2ECC71]" style={{ animation: 'pulse-dot 2s ease-in-out infinite' }} />
                  <span>Sell on Green Africa Farm Mobile App</span>
                </div>
                <button
                  onClick={() => navigate('/login')}
                  className="px-7 py-4 rounded-full text-sm sm:text-base font-bold bg-white text-[#0A0A0A] border-0 cursor-pointer hover:bg-[#E8F5EE] hover:text-[#0B4A2D] transition-all"
                  style={{ boxShadow: '0 4px 20px rgba(0,0,0,0.15)' }}
                >
                  Admin & Operations Portal
                </button>
              </div>
            </ScrollReveal>

            {/* Trust signals */}
            <ScrollReveal delay={1000} direction="up" distance={20}>
              <div className="flex flex-wrap items-center gap-x-6 gap-y-2 mt-8">
                {['100% Free Listing', 'Direct In-App Chat', 'Verified Equipment'].map((item) => (
                  <div key={item} className="flex items-center gap-2 text-xs sm:text-sm text-white/50 font-medium">
                    <span className="text-[#2ECC71]"><CheckIcon /></span>
                    <span>{item}</span>
                  </div>
                ))}
              </div>
            </ScrollReveal>
          </div>
        </div>

        {/* Bottom gradient fade */}
        <div className="absolute bottom-0 left-0 right-0 h-32 bg-gradient-to-t from-white to-transparent z-10" />
      </section>

      {/* ═══════════════════════════════════════════════════════════
         FLOATING STATS BAR
         ═══════════════════════════════════════════════════════════ */}
      <section className="relative z-20 -mt-20">
        <div className="max-w-[1320px] mx-auto px-5 sm:px-8 lg:px-12">
          <ScrollReveal delay={200}>
            <div className="glass-card rounded-3xl p-6 sm:p-8 lg:p-10" style={{ boxShadow: '0 25px 80px -12px rgba(0,0,0,0.12)' }}>
              <div className="grid grid-cols-2 lg:grid-cols-4 gap-6 lg:gap-8">
                {STATS.map((stat, idx) => (
                  <div key={idx} className="text-center lg:text-left">
                    <div className="text-3xl sm:text-4xl md:text-5xl font-bold font-display text-[#0B4A2D] leading-none">
                      <AnimatedStat target={stat.target} suffix={stat.suffix} delay={idx * 200} />
                    </div>
                    <div className="text-xs sm:text-sm font-bold uppercase tracking-wider text-[#0A0A0A] mt-2 font-body">{stat.label}</div>
                    <div className="text-[11px] sm:text-xs text-[#6B6B6B] mt-1 font-normal font-body hidden sm:block">{stat.subtext}</div>
                  </div>
                ))}
              </div>
            </div>
          </ScrollReveal>
        </div>
      </section>

      {/* ═══════════════════════════════════════════════════════════
         CATEGORIES SECTION
         ═══════════════════════════════════════════════════════════ */}
      <section id="categories" className="pt-24 pb-20 lg:pt-32 lg:pb-28 bg-white">
        <div className="max-w-[1320px] mx-auto px-5 sm:px-8 lg:px-12">
          <ScrollReveal>
            <div className="text-center max-w-3xl mx-auto mb-14 lg:mb-20">
              <SectionLabel>Comprehensive Agricultural Catalog</SectionLabel>
              <h2 className="mt-5 text-3xl sm:text-4xl md:text-5xl lg:text-[3.5rem] font-bold font-display text-[#0A0A0A] leading-[1.1] tracking-tight">
                Everything Modern Farms Need to{' '}
                <span className="text-gradient-green">Grow</span>
              </h2>
              <p className="mt-4 text-base sm:text-lg text-[#6B6B6B] leading-relaxed font-normal font-body max-w-2xl mx-auto">
                From heavy mechanization and drought-resilient seeds to bio-fertilizers, livestock feeds, and field implements
              </p>
            </div>
          </ScrollReveal>

          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-5 lg:gap-6">
            {CATEGORIES.map((cat, idx) => (
              <ScrollReveal key={cat.id} delay={idx * 100}>
                <div className="group rounded-2xl overflow-hidden bg-white border border-[#E8E8E8] hover-lift cursor-pointer h-full flex flex-col">
                  <div className="relative h-52 overflow-hidden bg-[#F5F5F5]">
                    <img src={cat.image} alt={cat.title} className="w-full h-full object-cover transition-transform duration-700 ease-out group-hover:scale-110" />
                    <div className="absolute inset-0 bg-gradient-to-t from-black/50 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500" />
                    <div className="absolute top-4 left-4">
                      <span className="px-3 py-1 rounded-full text-[10px] font-bold uppercase tracking-widest bg-[#0B4A2D] text-white shadow-sm">{cat.tag}</span>
                    </div>
                  </div>
                  <div className="p-6 flex-1 flex flex-col justify-between">
                    <div>
                      <h3 className="text-lg sm:text-xl font-bold font-display text-[#0A0A0A] mb-2 group-hover:text-[#0B4A2D] transition-colors duration-300">{cat.title}</h3>
                      <p className="text-sm text-[#6B6B6B] leading-relaxed font-normal font-body">{cat.description}</p>
                    </div>
                    <div className="mt-5 pt-4 border-t border-[#E8E8E8] flex items-center justify-between">
                      <span className="text-xs font-bold text-[#0B4A2D] uppercase tracking-wider font-body">Explore & List</span>
                      <ArrowRight className="w-4 h-4 text-[#0B4A2D] transition-transform group-hover:translate-x-1 duration-300" />
                    </div>
                  </div>
                </div>
              </ScrollReveal>
            ))}
          </div>
        </div>
      </section>

      {/* ═══════════════════════════════════════════════════════════
         HOW IT WORKS — Timeline
         ═══════════════════════════════════════════════════════════ */}
      <section id="how-it-works" className="py-20 lg:py-28 bg-[#F5F5F5]">
        <div className="max-w-[1320px] mx-auto px-5 sm:px-8 lg:px-12">
          <ScrollReveal>
            <div className="text-center max-w-3xl mx-auto mb-14 lg:mb-20">
              <SectionLabel>Streamlined Selling Workflow</SectionLabel>
              <h2 className="mt-5 text-3xl sm:text-4xl md:text-5xl lg:text-[3.5rem] font-bold font-display text-[#0A0A0A] leading-[1.1] tracking-tight">
                How Green Africa Farm{' '}
                <span className="text-gradient-green">Works</span>
              </h2>
              <p className="mt-4 text-base sm:text-lg text-[#6B6B6B] leading-relaxed font-normal font-body max-w-2xl mx-auto">
                A transparent path from store creation to mobile discovery, live chat negotiations, and regional farm delivery
              </p>
            </div>
          </ScrollReveal>

          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6 lg:gap-12">
            {STEPS.map((step, idx) => (
              <ScrollReveal key={step.number} delay={idx * 150}>
                <div className={`bg-white rounded-2xl p-7 sm:p-8 border border-[#E8E8E8] hover-lift h-full flex flex-col ${idx < STEPS.length - 1 ? 'timeline-connector' : ''}`}>
                  <div className="flex items-center gap-4 mb-6">
                    <div className="w-14 h-14 rounded-2xl bg-[#0A0A0A] text-white font-display font-bold text-xl flex items-center justify-center flex-shrink-0">
                      {step.number}
                    </div>
                    <div className="h-[1px] flex-1 bg-gradient-to-r from-[#E8E8E8] to-transparent" />
                  </div>
                  <h3 className="text-xl sm:text-2xl font-bold font-display text-[#0A0A0A] mb-3">{step.title}</h3>
                  <p className="text-sm sm:text-base text-[#6B6B6B] leading-relaxed mb-6 font-normal font-body flex-1">{step.description}</p>
                  <div className="pt-5 border-t border-[#E8E8E8] space-y-3">
                    {step.tips.map((tip, tIdx) => (
                      <div key={tIdx} className="flex items-start gap-2.5 text-sm text-[#0A0A0A]/80 font-body">
                        <span className="text-[#1B7A4A] mt-0.5 flex-shrink-0"><CheckIcon /></span>
                        <span className="font-normal">{tip}</span>
                      </div>
                    ))}
                  </div>
                </div>
              </ScrollReveal>
            ))}
          </div>

          <ScrollReveal delay={400}>
            <div className="mt-14 text-center">
              <button onClick={() => navigate('/merchant-signup')} className="btn-primary px-8 py-4 rounded-full text-sm sm:text-base inline-flex items-center gap-2">
                <span>Open Your Merchant Store — 100% Free</span>
                <ArrowRight className="w-4 h-4" />
              </button>
              <p className="text-xs text-[#6B6B6B] mt-3 font-normal font-body">No setup fees, subscriptions, or hidden charges</p>
            </div>
          </ScrollReveal>
        </div>
      </section>

      {/* ═══════════════════════════════════════════════════════════
         FEATURES — Zigzag Alternating Layout
         ═══════════════════════════════════════════════════════════ */}
      <section id="features" className="py-20 lg:py-28 bg-white">
        <div className="max-w-[1320px] mx-auto px-5 sm:px-8 lg:px-12">
          <ScrollReveal>
            <div className="text-center max-w-3xl mx-auto mb-14 lg:mb-20">
              <SectionLabel>Empowering Agro-Merchants</SectionLabel>
              <h2 className="mt-5 text-3xl sm:text-4xl md:text-5xl lg:text-[3.5rem] font-bold font-display text-[#0A0A0A] leading-[1.1] tracking-tight">
                Engineered for Modern Agricultural{' '}
                <span className="text-gradient-green">Commerce</span>
              </h2>
              <p className="mt-4 text-base sm:text-lg text-[#6B6B6B] leading-relaxed font-normal font-body max-w-2xl mx-auto">
                Purpose-built digital tools to display inventory, communicate with rural growers, track orders, and scale your brand
              </p>
            </div>
          </ScrollReveal>

          <div className="space-y-16 lg:space-y-24">
            {FEATURES.map((feature, idx) => (
              <ScrollReveal key={feature.id} delay={100}>
                <div className={`grid grid-cols-1 lg:grid-cols-2 gap-8 lg:gap-16 items-center ${idx % 2 !== 0 ? 'lg:direction-reverse' : ''}`}
                  style={idx % 2 !== 0 ? { direction: 'rtl' } : {}}
                >
                  {/* Image */}
                  <div className="relative rounded-2xl overflow-hidden group" style={{ direction: 'ltr' }}>
                    <div className="aspect-[4/3] overflow-hidden rounded-2xl">
                      <img
                        src={feature.image}
                        alt={feature.title}
                        className="w-full h-full object-cover transition-transform duration-700 ease-out group-hover:scale-105"
                      />
                    </div>
                    <div className="absolute top-4 left-4">
                      <span className="px-3 py-1.5 rounded-full text-[10px] font-bold uppercase tracking-widest bg-[#0B4A2D] text-white shadow-lg">{feature.tag}</span>
                    </div>
                  </div>

                  {/* Text */}
                  <div className="space-y-5" style={{ direction: 'ltr' }}>
                    <div className="inline-flex items-center gap-2 px-3 py-1 rounded-lg bg-[#E8F5EE] text-[#0B4A2D]">
                      <span className="w-1.5 h-1.5 rounded-full bg-[#1B7A4A]" />
                      <span className="text-[11px] font-bold uppercase tracking-widest font-body">{feature.tag}</span>
                    </div>
                    <h3 className="text-2xl sm:text-3xl lg:text-4xl font-bold font-display text-[#0A0A0A] leading-[1.15] tracking-tight">{feature.title}</h3>
                    <p className="text-base sm:text-lg text-[#6B6B6B] leading-relaxed font-normal font-body">{feature.description}</p>
                    <div className="pt-2">
                      <button className="btn-secondary px-6 py-3 rounded-full text-sm inline-flex items-center gap-2 font-body">
                        <span>Learn More</span>
                        <ArrowRight className="w-4 h-4" />
                      </button>
                    </div>
                  </div>
                </div>
              </ScrollReveal>
            ))}
          </div>
        </div>
      </section>

      {/* ═══════════════════════════════════════════════════════════
         MARQUEE GALLERY
         ═══════════════════════════════════════════════════════════ */}
      <section className="py-16 lg:py-20 bg-[#F5F5F5] overflow-hidden" style={{ '--marquee-bg': '#F5F5F5' }}>
        <div className="max-w-[1320px] mx-auto px-5 sm:px-8 lg:px-12 mb-10">
          <ScrollReveal>
            <div className="text-center max-w-2xl mx-auto space-y-3">
              <span className="text-[11px] font-bold uppercase tracking-[0.15em] text-[#6B6B6B] font-body">Visual Showcase</span>
              <h3 className="text-2xl sm:text-3xl lg:text-4xl font-bold font-display text-[#0A0A0A] tracking-tight">
                Agricultural Excellence in <span className="text-gradient-green">Action</span>
              </h3>
              <p className="text-sm sm:text-base text-[#6B6B6B] font-normal font-body">
                Explore verified equipment specifications, real-time inventory readiness, and nationwide logistics infrastructure
              </p>
            </div>
          </ScrollReveal>
        </div>
        <MarqueeGallery items={GALLERY_ITEMS} speed={40} />
      </section>

      {/* ═══════════════════════════════════════════════════════════
         PRICING
         ═══════════════════════════════════════════════════════════ */}
      <section id="pricing" className="py-20 lg:py-28 bg-white">
        <div className="max-w-[1320px] mx-auto px-5 sm:px-8 lg:px-12">
          <ScrollReveal>
            <div className="text-center max-w-3xl mx-auto mb-14 lg:mb-20">
              <SectionLabel>Zero-Risk Early Access</SectionLabel>
              <h2 className="mt-5 text-3xl sm:text-4xl md:text-5xl lg:text-[3.5rem] font-bold font-display text-[#0A0A0A] leading-[1.1] tracking-tight">
                Transparent Merchant{' '}
                <span className="text-gradient-green">Tiers</span>
              </h2>
              <p className="mt-4 text-base sm:text-lg text-[#6B6B6B] leading-relaxed font-normal font-body max-w-2xl mx-auto">
                Enjoy full platform access, in-app farmer chat, and catalog tools completely free during our launch program
              </p>
            </div>
          </ScrollReveal>

          <div className="grid grid-cols-1 lg:grid-cols-3 gap-5 lg:gap-6 items-stretch">
            {PRICING.map((plan, idx) => (
              <ScrollReveal key={idx} delay={idx * 120}>
                <div className={`rounded-2xl p-7 sm:p-8 border flex flex-col justify-between h-full hover-lift relative ${plan.isPopular ? 'pricing-popular border-transparent' : 'bg-white border-[#E8E8E8]'}`}>
                  {plan.isPopular && (
                    <div className="absolute -top-3.5 left-1/2 -translate-x-1/2 px-4 py-1.5 rounded-full bg-[#1B7A4A] text-white text-[10px] font-bold tracking-wider uppercase shadow-lg">
                      Recommended
                    </div>
                  )}
                  <div>
                    <div className="flex justify-between items-start mb-4">
                      <h3 className={`text-xl sm:text-2xl font-bold font-display ${plan.isPopular ? 'text-white' : 'text-[#0A0A0A]'}`}>{plan.name}</h3>
                      <span className={`text-[10px] font-bold px-2.5 py-1 rounded-full border tracking-wider uppercase font-body ${plan.isPopular ? 'pricing-commission' : 'bg-[#E8F5EE] text-[#0B4A2D] border-[#0B4A2D]/20'}`}>
                        {plan.commission}
                      </span>
                    </div>
                    <p className={`text-sm mb-6 font-normal font-body ${plan.isPopular ? 'pricing-desc' : 'text-[#6B6B6B]'}`}>{plan.description}</p>

                    <div className={`flex items-baseline gap-2 mb-6 pb-6 border-b ${plan.isPopular ? 'pricing-divider' : 'border-[#E8E8E8]'}`}>
                      <span className={`text-5xl sm:text-6xl font-bold font-display leading-none ${plan.isPopular ? 'text-white' : 'text-[#0A0A0A]'}`}>${plan.price}</span>
                      <span className={`text-base font-semibold font-body ${plan.isPopular ? 'text-white/60' : 'text-[#6B6B6B]'}`}>{plan.period}</span>
                    </div>

                    <ul className="space-y-3 mb-8 list-none p-0 m-0">
                      {plan.features.map((feat, fIdx) => (
                        <li key={fIdx} className="flex items-start gap-2.5 text-sm font-body">
                          <span className={`mt-0.5 flex-shrink-0 ${plan.isPopular ? 'pricing-check' : 'text-[#1B7A4A]'}`}><CheckIcon /></span>
                          <span className={`font-normal ${plan.isPopular ? 'pricing-feature-text' : 'text-[#0A0A0A]/80'}`}>{feat}</span>
                        </li>
                      ))}
                    </ul>
                  </div>

                  <button
                    onClick={() => navigate('/merchant-signup')}
                    className={`w-full py-3.5 sm:py-4 rounded-full text-sm font-bold text-center transition-all cursor-pointer border-0 font-body ${plan.isPopular ? 'pricing-cta' : 'btn-primary'}`}
                  >
                    {plan.cta}
                  </button>
                </div>
              </ScrollReveal>
            ))}
          </div>

          <ScrollReveal delay={400}>
            <div className="mt-10 text-center px-6 py-4 rounded-2xl bg-[#F5F5F5] border border-[#E8E8E8] max-w-2xl mx-auto">
              <p className="text-xs sm:text-sm font-medium text-[#6B6B6B] mb-0 font-body">
                No hidden fees, no credit card required. Free mobile app integration and in-app buyer chat included for all verified dealers.
              </p>
            </div>
          </ScrollReveal>
        </div>
      </section>

      {/* ═══════════════════════════════════════════════════════════
         FINAL CTA — Dark Section
         ═══════════════════════════════════════════════════════════ */}
      <section className="py-24 lg:py-32 bg-[#0A0A0A] text-white relative overflow-hidden">
        {/* Subtle gradient orb */}
        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[600px] h-[600px] rounded-full opacity-20 pointer-events-none" style={{
          background: 'radial-gradient(circle, rgba(11,74,45,0.5) 0%, transparent 70%)',
          filter: 'blur(80px)',
        }} />

        <div className="relative z-10 max-w-[900px] mx-auto px-5 sm:px-8 text-center">
          <ScrollReveal>
            <SectionLabel dark>Transform Your Enterprise</SectionLabel>
          </ScrollReveal>

          <ScrollReveal delay={200}>
            <h2 className="mt-6 text-3xl sm:text-4xl md:text-5xl lg:text-6xl xl:text-[4rem] font-bold font-display leading-[1.08] tracking-tight">
              Ready to Supply the Next Generation of African{' '}
              <span style={{
                background: 'linear-gradient(135deg, #2ECC71 0%, #1B7A4A 100%)',
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
                backgroundClip: 'text',
              }}>
                Farmers?
              </span>
            </h2>
          </ScrollReveal>

          <ScrollReveal delay={400}>
            <p className="mt-6 text-base sm:text-lg md:text-xl text-white/55 max-w-2xl mx-auto leading-relaxed font-normal font-body">
              List your farm equipment, fertilizer stocks, seeds, and tools today. Connect with growers directly through our seamless mobile ecosystem.
            </p>
          </ScrollReveal>

          <ScrollReveal delay={600}>
            <div className="flex flex-col sm:flex-row items-center justify-center gap-4 mt-10">
              <div className="px-7 py-4 rounded-full bg-white/8 backdrop-blur-sm border border-white/12 text-white text-sm sm:text-base font-semibold flex items-center gap-2.5">
                <span className="w-2 h-2 rounded-full bg-[#2ECC71]" style={{ animation: 'pulse-dot 2s ease-in-out infinite' }} />
                <span>Merchants Sell on Mobile App</span>
              </div>
              <button
                onClick={() => navigate('/login')}
                className="px-7 py-4 rounded-full text-sm sm:text-base font-bold bg-white text-[#0A0A0A] border-0 cursor-pointer hover:bg-[#E8F5EE] hover:text-[#0B4A2D] transition-all"
              >
                Admin & Operations Portal
              </button>
            </div>
          </ScrollReveal>
        </div>
      </section>

      {/* ═══════════════════════════════════════════════════════════
         FOOTER
         ═══════════════════════════════════════════════════════════ */}
      <footer className="bg-[#0A0A0A] text-white border-t border-white/5 pt-16 pb-10">
        <div className="max-w-[1320px] mx-auto px-5 sm:px-8 lg:px-12">
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-10 lg:gap-12 pb-10 border-b border-white/8">

            {/* Brand Column */}
            <div className="lg:col-span-2 space-y-4">
              <div className="flex items-center gap-3">
                <img src={agriShopIcon} alt="Green Africa Farm" className="w-11 h-11 object-contain rounded-xl" />
                <div>
                  <span className="text-lg font-bold font-display text-white tracking-tight">
                    Green Africa <span className="text-[#1B7A4A]">Farm</span>
                  </span>
                  <p className="text-[10px] font-bold uppercase tracking-widest text-white/40 -mt-0.5 font-body">
                    Agricultural Supply & Mechanization
                  </p>
                </div>
              </div>
              <p className="text-sm text-white/40 max-w-sm leading-relaxed font-normal font-body">
                Connecting agricultural input merchants, equipment dealers, and seed suppliers directly to farmers with real-time in-app mobile chat.
              </p>
              <div className="flex items-center gap-2 text-xs text-[#2ECC71] font-normal font-body">
                <span className="w-2 h-2 rounded-full bg-[#2ECC71]" style={{ animation: 'pulse-dot 2s ease-in-out infinite' }} />
                <span>Mobile App Farmer Inquiries Active 24/7</span>
              </div>
            </div>

            {/* Categories Column */}
            <div>
              <h4 className="text-xs font-bold tracking-wider text-white mb-4 uppercase font-body">Input Categories</h4>
              <ul className="space-y-2.5 text-sm text-white/40 list-none p-0 m-0">
                {['Bio-Fertilizers & Soil', 'Eco Crop Protection', 'Certified Seeds', 'Farm Machinery', 'Livestock Feeds', 'Field Hand Tools'].map((item) => (
                  <li key={item}>
                    <a href="#categories" className="hover:text-[#2ECC71] transition-colors font-normal no-underline text-white/40 font-body">{item}</a>
                  </li>
                ))}
              </ul>
            </div>

            {/* Merchants Column */}
            <div>
              <h4 className="text-xs font-bold tracking-wider text-white mb-4 uppercase font-body">For Merchants</h4>
              <ul className="space-y-2.5 text-sm text-white/40 list-none p-0 m-0">
                <li className="text-[#2ECC71] font-medium text-xs font-body">Manage on Mobile App</li>
                <li><button onClick={() => navigate('/login')} className="hover:text-[#2ECC71] transition-colors font-normal bg-transparent border-0 text-white/40 cursor-pointer p-0 font-body text-sm">Admin & Staff Portal</button></li>
                <li><a href="#how-it-works" className="hover:text-[#2ECC71] transition-colors font-normal no-underline text-white/40 font-body">Direct Chat Flow</a></li>
                <li><a href="#pricing" className="hover:text-[#2ECC71] transition-colors font-normal no-underline text-white/40 font-body">Zero Commission</a></li>
              </ul>
            </div>

            {/* Contact Column */}
            <div>
              <h4 className="text-xs font-bold tracking-wider text-white mb-4 uppercase font-body">Support & Contact</h4>
              <ul className="space-y-2.5 text-sm text-white/40 list-none p-0 m-0">
                <li className="font-medium text-white font-body">support@greenafricafarm.com</li>
                <li className="font-medium text-white font-body">Merchant Helpline: 24/7</li>
                <li className="text-xs text-white/30 pt-1 font-normal font-body">Dealer Verification & Technical Assistance</li>
                <li className="pt-1">
                  <a href="/privacy-policy" className="text-xs text-[#2ECC71] hover:underline font-medium font-body no-underline">Privacy Policy & Compliance →</a>
                </li>
              </ul>
            </div>
          </div>

          {/* Bottom Bar */}
          <div className="pt-8 flex flex-col sm:flex-row items-center justify-between text-xs text-white/30 gap-3 font-normal font-body">
            <p className="mb-0">&copy; 2026 Green Africa Farm. All rights reserved.</p>
            <div className="flex items-center gap-6">
              <a href="/privacy-policy" className="hover:text-white transition-colors no-underline text-white/40">Privacy Policy</a>
              <span>Empowering farmers and agro-dealers through transparent direct commerce.</span>
              <a href="#" className="hover:text-white transition-colors no-underline text-white/30">Back to top ↑</a>
            </div>
          </div>
        </div>
      </footer>

    </div>
  );
}
