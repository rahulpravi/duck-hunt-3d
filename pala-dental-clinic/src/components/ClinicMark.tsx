import React from "react";

export function ClinicLogo({
  dark = false,
}: {
  dark?: boolean;
}) {
  return (
    <span className="inline-flex items-center gap-3 text-left">
      <span
        className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border ${
          dark
            ? "border-[#C69249]/40 bg-[#3B2519]"
            : "border-[#C69249]/35 bg-[#FAF7F4]"
        } shadow-xs`}
        aria-hidden="true"
      >
        <svg
          width="24"
          height="24"
          viewBox="0 0 32 32"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
          aria-hidden="true"
        >
          <path
            d="M10.4 6.5C7 6.5 5 9.5 5.4 13.7C5.8 17.9 7.6 21.8 8.9 26.5C9.5 28.7 11.4 28.6 12.3 26.7L14.7 21.2C15.3 19.7 16.7 19.7 17.3 21.2L19.7 26.7C20.6 28.6 22.5 28.7 23.1 26.5C24.4 21.8 26.2 17.9 26.6 13.7C27 9.5 25 6.5 21.6 6.5C19 6.5 17.4 7.8 16 7.8C14.6 7.8 13 6.5 10.4 6.5Z"
            fill={dark ? "#FAF7F4" : "#8C4A1C"}
            stroke="#C69249"
            strokeWidth="1.5"
            strokeLinejoin="round"
          />
          <path
            d="M12.2 11.6C13.6 12.7 18.4 12.7 19.8 11.6"
            stroke={dark ? "#8C4A1C" : "#FAF7F4"}
            strokeWidth="1.5"
            strokeLinecap="round"
          />
        </svg>
      </span>
      <span className="flex flex-col leading-tight">
        <span
          className={`font-display text-sm font-bold tracking-tight sm:text-base ${
            dark ? "text-white" : "text-[#2B1B12]"
          }`}
        >
          Porunnolil Pala Dental
        </span>
        <span
          className={`text-[11px] font-medium tracking-wide uppercase ${
            dark ? "text-[#E6C79C]" : "text-[#733B14]"
          }`}
        >
          Clinic &amp; Implants
        </span>
      </span>
    </span>
  );
}

export function IsoTrustPill() {
  return (
    <div className="inline-flex w-fit max-w-full flex-wrap items-center gap-x-2 gap-y-1 rounded-2xl border border-[#C69249]/55 bg-[#FAF7F4] px-3 py-1.5 shadow-xs sm:rounded-full sm:px-3.5">
      <span className="inline-flex items-center gap-1.5">
        <svg
          width="17"
          height="17"
          viewBox="0 0 24 24"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
          aria-hidden="true"
          className="shrink-0"
        >
          <path
            d="M12 2.5L4.5 5.6V11.3C4.5 16.2 7.7 20.6 12 21.8C16.3 20.6 19.5 16.2 19.5 11.3V5.6L12 2.5Z"
            fill="#8C4A1C"
            stroke="#C69249"
            strokeWidth="1.4"
            strokeLinejoin="round"
          />
          <path
            d="M8.8 12.1L10.9 14.2L15.4 9.7"
            stroke="#FFFFFF"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
        </svg>
        <span className="whitespace-nowrap text-[11px] font-semibold tracking-wide text-[#2B1B12] sm:text-xs">
          ISO 9001:2015 Certified
        </span>
      </span>
      <span
        className="hidden h-3 w-px bg-[#C69249]/60 sm:inline-block"
        aria-hidden="true"
      />
      <span className="whitespace-nowrap rounded-full bg-[#EBF5F2] px-2 py-0.5 text-[10px] font-semibold text-[#135D54] sm:text-[11px]">
        Super Speciality Centre
      </span>
    </div>
  );
}
