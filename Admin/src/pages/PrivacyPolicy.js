import React from 'react';
import { useNavigate } from 'react-router-dom';
import agriShopIcon from '../assets/agri-shop-icon.svg';

export default function PrivacyPolicy() {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen bg-[#07130B] text-white font-body selection:bg-[#1B7A4A] selection:text-white">
      {/* Header */}
      <header className="border-b border-white/10 bg-[#07130B]/90 backdrop-blur-md sticky top-0 z-50">
        <div className="max-w-5xl mx-auto px-4 sm:px-6 h-20 flex items-center justify-between">
          <div 
            onClick={() => navigate('/')} 
            className="flex items-center gap-3 cursor-pointer select-none"
          >
            <img src={agriShopIcon} alt="Green Africa Farm" className="w-10 h-10 object-contain rounded-xl bg-white p-1 shadow-sm" />
            <div>
              <span className="text-xl font-bold font-display text-white tracking-tight">
                Green Africa <span className="text-[#2ECC71]">Farm</span>
              </span>
              <p className="text-[10px] font-bold uppercase tracking-widest text-white/40 -mt-0.5">
                Privacy & Data Governance
              </p>
            </div>
          </div>

          <button
            onClick={() => navigate('/')}
            className="text-xs sm:text-sm font-medium px-4 py-2 rounded-xl bg-white/5 hover:bg-white/10 text-white/80 hover:text-white border border-white/10 transition-colors flex items-center gap-1.5 cursor-pointer"
          >
            <span>←</span> Back to Home
          </button>
        </div>
      </header>

      {/* Main Content */}
      <main className="max-w-4xl mx-auto px-4 sm:px-6 py-12 sm:py-16">
        {/* Title Badge */}
        <div className="mb-8">
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#1B7A4A]/20 border border-[#2ECC71]/30 text-[#2ECC71] text-xs font-semibold uppercase tracking-wider mb-4">
            Official Policy
          </div>
          <h1 className="text-3xl sm:text-5xl font-extrabold font-display tracking-tight text-white mb-3">
            Privacy Policy
          </h1>
          <p className="text-sm sm:text-base text-white/60">
            Last Updated: March 2026 • Effective Date: March 2026
          </p>
        </div>

        {/* Policy Body */}
        <div className="space-y-10 text-white/80 leading-relaxed text-sm sm:text-base font-normal">
          {/* Section 1 */}
          <section className="bg-white/[0.02] border border-white/10 rounded-2xl p-6 sm:p-8">
            <h2 className="text-xl sm:text-2xl font-bold text-white mb-3 flex items-center gap-3 font-display">
              <span className="w-8 h-8 rounded-lg bg-[#1B7A4A]/40 text-[#2ECC71] flex items-center justify-center text-sm font-mono font-bold">1</span>
              Introduction
            </h2>
            <p className="text-white/70">
              Welcome to <strong>Green Africa Farm</strong> ("we", "our", "us"). We operate the Green Africa Farm mobile application and merchant administrative dashboard. We are committed to protecting your personal information and your right to privacy.
            </p>
            <p className="text-white/70 mt-3">
              This Privacy Policy explains what information we collect, how we use it, how it is protected, and your rights in relation to your personal data when you use our mobile application and online services.
            </p>
          </section>

          {/* Section 2 */}
          <section className="bg-white/[0.02] border border-white/10 rounded-2xl p-6 sm:p-8">
            <h2 className="text-xl sm:text-2xl font-bold text-white mb-3 flex items-center gap-3 font-display">
              <span className="w-8 h-8 rounded-lg bg-[#1B7A4A]/40 text-[#2ECC71] flex items-center justify-center text-sm font-mono font-bold">2</span>
              Information We Collect
            </h2>
            <p className="text-white/70 mb-4">
              We collect information that you voluntarily provide to us when registering on the App, expressing interest in obtaining products and services, or communicating directly with merchants:
            </p>
            <ul className="list-disc pl-6 space-y-2 text-white/70">
              <li><strong className="text-white">Account Information:</strong> Name, phone number, email address, profile avatar, and secure authentication tokens.</li>
              <li><strong className="text-white">Commerce & Order Information:</strong> Delivery address, order history, selected input items, and transaction references.</li>
              <li><strong className="text-white">Communication Data:</strong> In-app chat messages, buyer-merchant negotiations, and customer support inquiries.</li>
              <li><strong className="text-white">Location Data:</strong> Approximate delivery coordinates (only when granted explicitly by the user to calculate transport and order delivery).</li>
              <li><strong className="text-white">Device Information:</strong> Device model, operating system version, and anonymous unique device identifiers used solely for application diagnostics and security.</li>
            </ul>
          </section>

          {/* Section 3 */}
          <section className="bg-white/[0.02] border border-white/10 rounded-2xl p-6 sm:p-8">
            <h2 className="text-xl sm:text-2xl font-bold text-white mb-3 flex items-center gap-3 font-display">
              <span className="w-8 h-8 rounded-lg bg-[#1B7A4A]/40 text-[#2ECC71] flex items-center justify-center text-sm font-mono font-bold">3</span>
              How We Use Your Information
            </h2>
            <ul className="list-disc pl-6 space-y-2 text-white/70">
              <li>To create and manage your user account.</li>
              <li>To process and deliver agricultural supplies and machinery orders.</li>
              <li>To enable real-time messaging between farmers and agro-dealers.</li>
              <li>To send order status updates, delivery alerts, and security notifications.</li>
              <li>To improve application performance, diagnose crashes, and enhance user experience.</li>
              <li>To comply with applicable legal and financial obligations.</li>
            </ul>
          </section>

          {/* Section 4 */}
          <section className="bg-white/[0.02] border border-white/10 rounded-2xl p-6 sm:p-8">
            <h2 className="text-xl sm:text-2xl font-bold text-white mb-3 flex items-center gap-3 font-display">
              <span className="w-8 h-8 rounded-lg bg-[#1B7A4A]/40 text-[#2ECC71] flex items-center justify-center text-sm font-mono font-bold">4</span>
              Data Sharing & Third Parties
            </h2>
            <p className="text-white/70 mb-3">
              We <strong className="text-white">do not sell or rent</strong> your personal information to third parties. We share data only with:
            </p>
            <ul className="list-disc pl-6 space-y-2 text-white/70">
              <li><strong className="text-white">Verified Merchants & Logistics:</strong> To fulfill and transport orders to your designated location.</li>
              <li><strong className="text-white">Payment Gateways:</strong> Secure, PCI-DSS compliant payment providers (such as Chapa) to handle payment processing. We do not store raw credit card or banking PINs on our servers.</li>
              <li><strong className="text-white">Legal Authorities:</strong> Only when required by law or lawful requests from judicial bodies.</li>
            </ul>
          </section>

          {/* Section 5 */}
          <section className="bg-white/[0.02] border border-white/10 rounded-2xl p-6 sm:p-8">
            <h2 className="text-xl sm:text-2xl font-bold text-white mb-3 flex items-center gap-3 font-display">
              <span className="w-8 h-8 rounded-lg bg-[#1B7A4A]/40 text-[#2ECC71] flex items-center justify-center text-sm font-mono font-bold">5</span>
              Data Security
            </h2>
            <p className="text-white/70">
              We implement industry-standard technical and organizational security measures designed to protect the security of any personal information we process. All communications between the mobile application, web portal, and backend APIs are encrypted in transit using Transport Layer Security (HTTPS/TLS).
            </p>
          </section>

          {/* Section 6 */}
          <section className="bg-white/[0.02] border border-white/10 rounded-2xl p-6 sm:p-8">
            <h2 className="text-xl sm:text-2xl font-bold text-white mb-3 flex items-center gap-3 font-display">
              <span className="w-8 h-8 rounded-lg bg-[#1B7A4A]/40 text-[#2ECC71] flex items-center justify-center text-sm font-mono font-bold">6</span>
              Data Retention & Account Deletion
            </h2>
            <p className="text-white/70">
              We retain personal data as long as your account is active or necessary to fulfill service commitments. 
            </p>
            <p className="text-white/70 mt-3">
              You have the right to request the deletion of your account and associated personal data at any time. You can submit an account and data deletion request directly inside the App settings or by sending an email with the subject "Account Deletion Request" to:
            </p>
            <div className="mt-3 p-3 bg-white/5 rounded-xl border border-white/10 text-[#2ECC71] font-mono text-sm inline-block">
              privacy@greenafricafarm.com
            </div>
          </section>

          {/* Section 7 */}
          <section className="bg-white/[0.02] border border-white/10 rounded-2xl p-6 sm:p-8">
            <h2 className="text-xl sm:text-2xl font-bold text-white mb-3 flex items-center gap-3 font-display">
              <span className="w-8 h-8 rounded-lg bg-[#1B7A4A]/40 text-[#2ECC71] flex items-center justify-center text-sm font-mono font-bold">7</span>
              Children's Privacy
            </h2>
            <p className="text-white/70">
              Our service is not targeted at or intended for children under the age of 13. We do not knowingly collect or solicit personal data from children under 13. If you believe a child has provided us with personal information, please contact us immediately.
            </p>
          </section>

          {/* Section 8 */}
          <section className="bg-white/[0.02] border border-white/10 rounded-2xl p-6 sm:p-8">
            <h2 className="text-xl sm:text-2xl font-bold text-white mb-3 flex items-center gap-3 font-display">
              <span className="w-8 h-8 rounded-lg bg-[#1B7A4A]/40 text-[#2ECC71] flex items-center justify-center text-sm font-mono font-bold">8</span>
              Contact Information
            </h2>
            <p className="text-white/70">
              If you have questions, comments, or concerns about this Privacy Policy, our data practices, or to exercise your privacy rights, please reach out to us:
            </p>
            <div className="mt-4 space-y-1.5 text-white/80">
              <p><strong className="text-white">Organization:</strong> Green Africa Farm / Rise Creative Technology PLC</p>
              <p><strong className="text-white">Email:</strong> privacy@greenafricafarm.com / support@greenafricafarm.com</p>
              <p><strong className="text-white">Location:</strong> Addis Ababa, Ethiopia</p>
            </div>
          </section>
        </div>
      </main>

      {/* Footer */}
      <footer className="border-t border-white/10 py-8 bg-[#040C07] text-center text-xs text-white/40">
        <div className="max-w-5xl mx-auto px-4">
          <p>© 2026 Green Africa Farm • Rise Creative Technology PLC. All rights reserved.</p>
        </div>
      </footer>
    </div>
  );
}
