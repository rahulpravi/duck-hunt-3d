"use client";

import { CalendarCheck, Phone } from "lucide-react";
import { CLINIC_INFO } from "@/data/clinic";
import { useBooking } from "./BookingContext";

export function MobileBottomBar() {
  const { openBooking } = useBooking();

  return (
    <div
      role="region"
      aria-label="Quick mobile contact and booking actions"
      className="fixed inset-x-0 bottom-0 z-30 border-t border-[#DECFC2] bg-white/95 px-4 pt-2.5 pb-[max(0.75rem,env(safe-area-inset-bottom))] shadow-[0_-6px_24px_rgba(43,27,18,0.08)] backdrop-blur-md md:hidden"
    >
      <div className="mx-auto grid max-w-md grid-cols-2 gap-2.5">
        <a
          href={CLINIC_INFO.phoneHref}
          className="inline-flex min-h-[48px] items-center justify-center gap-1.5 rounded-xl border border-[#8C4A1C] bg-[#FAF7F4] px-3 py-2.5 text-[13px] font-bold whitespace-nowrap text-[#8C4A1C] active:bg-[#F2EAE2]"
        >
          <Phone className="h-4 w-4 shrink-0" aria-hidden="true" />
          <span>Call Now</span>
        </a>
        <button
          type="button"
          onClick={() => openBooking()}
          className="inline-flex min-h-[48px] items-center justify-center gap-1.5 rounded-xl bg-[#8C4A1C] px-3 py-2.5 text-[13px] font-bold whitespace-nowrap text-white shadow-xs active:bg-[#733B14]"
        >
          <CalendarCheck className="h-4 w-4 shrink-0" aria-hidden="true" />
          <span>Book / WhatsApp</span>
        </button>
      </div>
    </div>
  );
}
