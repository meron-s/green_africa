import React, { useId } from "react";

/**
 * Crops an image into the silhouette of the African continent (+ Madagascar).
 * The hero photo is visible inside the Africa map shape via an SVG mask.
 */
export default function AfricaMapImage({
  src,
  alt = "Hero image",
  className = "",
  shadow = "0 30px 60px -12px rgba(27, 67, 50, 0.3)",
  style = {},
  showOutline = true,
}) {
  const uid = useId().replace(/:/g, "");
  const maskId = `africa-mask-${uid}`;
  const glowId = `gaf-africa-glow-${uid}`;

  const africaPath = `M 210.0 55.0 C 217.5 50.3 225.0 44.8 235.0 42.0 C 245.0 39.2 257.5 38.3 270.0 38.0 C 282.5 37.7 297.5 38.3 310.0 40.0 C 322.5 41.7 334.2 45.5 345.0 48.0 C 355.8 50.5 365.8 52.7 375.0 55.0 C 384.2 57.3 393.3 58.2 400.0 62.0 C 406.7 65.8 413.3 71.7 415.0 78.0 C 416.7 84.3 409.5 91.3 410.0 100.0 C 410.5 108.7 414.7 118.3 418.0 130.0 C 421.3 141.7 425.5 156.7 430.0 170.0 C 434.5 183.3 440.0 196.7 445.0 210.0 C 450.0 223.3 455.0 237.5 460.0 250.0 C 465.0 262.5 469.2 275.0 475.0 285.0 C 480.8 295.0 490.0 301.7 495.0 310.0 C 500.0 318.3 504.5 326.7 505.0 335.0 C 505.5 343.3 502.2 350.8 498.0 360.0 C 493.8 369.2 485.5 378.3 480.0 390.0 C 474.5 401.7 469.2 416.7 465.0 430.0 C 460.8 443.3 457.5 456.7 455.0 470.0 C 452.5 483.3 451.7 496.7 450.0 510.0 C 448.3 523.3 446.7 536.7 445.0 550.0 C 443.3 563.3 443.3 576.7 440.0 590.0 C 436.7 603.3 431.7 618.3 425.0 630.0 C 418.3 641.7 409.2 651.7 400.0 660.0 C 390.8 668.3 380.0 674.2 370.0 680.0 C 360.0 685.8 350.0 691.7 340.0 695.0 C 330.0 698.3 319.2 700.8 310.0 700.0 C 300.8 699.2 291.7 696.7 285.0 690.0 C 278.3 683.3 275.0 671.7 270.0 660.0 C 265.0 648.3 259.2 633.3 255.0 620.0 C 250.8 606.7 247.5 593.3 245.0 580.0 C 242.5 566.7 241.7 553.3 240.0 540.0 C 238.3 526.7 237.0 513.3 235.0 500.0 C 233.0 486.7 231.3 471.7 228.0 460.0 C 224.7 448.3 220.5 438.3 215.0 430.0 C 209.5 421.7 202.5 415.0 195.0 410.0 C 187.5 405.0 178.3 403.3 170.0 400.0 C 161.7 396.7 152.5 395.0 145.0 390.0 C 137.5 385.0 130.0 377.5 125.0 370.0 C 120.0 362.5 117.5 353.3 115.0 345.0 C 112.5 336.7 111.7 328.3 110.0 320.0 C 108.3 311.7 106.7 303.3 105.0 295.0 C 103.3 286.7 101.7 278.3 100.0 270.0 C 98.3 261.7 96.7 253.3 95.0 245.0 C 93.3 236.7 91.7 228.3 90.0 220.0 C 88.3 211.7 85.3 203.3 85.0 195.0 C 84.7 186.7 85.5 178.3 88.0 170.0 C 90.5 161.7 94.7 152.5 100.0 145.0 C 105.3 137.5 112.5 131.7 120.0 125.0 C 127.5 118.3 136.7 111.7 145.0 105.0 C 153.3 98.3 162.5 90.8 170.0 85.0 C 177.5 79.2 183.3 75.0 190.0 70.0 C 196.7 65.0 202.5 59.7 210.0 55.0 Z`;
  const madagascarPath = `M 520.0 520.0 C 524.2 519.2 530.8 524.2 535.0 530.0 C 539.2 535.8 544.2 545.8 545.0 555.0 C 545.8 564.2 543.3 576.7 540.0 585.0 C 536.7 593.3 530.0 603.3 525.0 605.0 C 520.0 606.7 513.3 601.7 510.0 595.0 C 506.7 588.3 505.0 575.0 505.0 565.0 C 505.0 555.0 507.5 542.5 510.0 535.0 C 512.5 527.5 515.8 520.8 520.0 520.0 Z`;

  return (
    <div
      className={`relative w-full max-w-full flex items-center justify-center ${className}`}
      style={{
        filter: shadow ? `drop-shadow(${shadow})` : undefined,
        ...style,
      }}
    >
      <svg
        viewBox="0 0 600 720"
        className="w-full h-auto block select-none"
        xmlns="http://www.w3.org/2000/svg"
        xmlnsXlink="http://www.w3.org/1999/xlink"
        role="img"
        aria-label={alt}
      >
        <defs>
          <mask id={maskId} maskUnits="userSpaceOnUse" x="0" y="0" width="600" height="720">
            <rect width="600" height="720" fill="#000" />
            <path d={africaPath} fill="#fff" />
            <path d={madagascarPath} fill="#fff" />
          </mask>
          <linearGradient id={glowId} x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stopColor="#1B4332" stopOpacity="0.14" />
            <stop offset="100%" stopColor="#1B4332" stopOpacity="0.1" />
          </linearGradient>
        </defs>

        <path d={africaPath} fill={`url(#${glowId})`} transform="translate(6 8)" />
        <path d={madagascarPath} fill="#1B4332" opacity="0.08" transform="translate(6 8)" />

        <image
          href={src}
          xlinkHref={src}
          x="40"
          y="30"
          width="500"
          height="660"
          preserveAspectRatio="xMidYMid slice"
          mask={`url(#${maskId})`}
          className="transition-transform duration-700 ease-out origin-center hover:scale-[1.03]"
        >
          <title>{alt}</title>
        </image>

        {showOutline ? (
          <>
            <path d={africaPath} fill="none" stroke="#1B4332" strokeWidth="2.75" strokeOpacity="0.42" strokeLinejoin="round" />
            <path d={madagascarPath} fill="none" stroke="#1B4332" strokeWidth="2" strokeOpacity="0.42" strokeLinejoin="round" />
            <path d={africaPath} fill="none" stroke="#1B4332" strokeWidth="1.25" strokeOpacity="0.55" strokeLinejoin="round" transform="translate(1.5 1.5)" />
          </>
        ) : null}
      </svg>
    </div>
  );
}
