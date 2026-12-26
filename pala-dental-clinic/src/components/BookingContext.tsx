"use client";

import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useId,
  useRef,
  useState,
} from "react";
import { AnimatePresence, LazyMotion, MotionConfig, domAnimation, m } from "framer-motion";
import { Calendar, CheckCircle2, Clock, MessageCircle, Phone, X } from "lucide-react";
import {
  APPOINTMENT_SLOTS,
  CLINIC_INFO,
  SERVICE_DROPDOWN_OPTIONS,
} from "@/data/clinic";

interface BookingContextValue {
  isOpen: boolean;
  selectedService: string;
  openBooking: (serviceName?: string) => void;
  closeBooking: () => void;
}

const BookingContext = createContext<BookingContextValue | null>(null);

export function useBooking() {
  const ctx = useContext(BookingContext);
  if (!ctx) {
    throw new Error("useBooking must be used within a BookingProvider");
  }
  return ctx;
}

export function BookingProvider({ children }: { children: React.ReactNode }) {
  const [isOpen, setIsOpen] = useState(false);
  const [selectedService, setSelectedService] = useState<string>(
    SERVICE_DROPDOWN_OPTIONS[0]
  );
  const lastFocusedRef = useRef<HTMLElement | null>(null);

  const openBooking = useCallback((serviceName?: string) => {
    if (typeof document !== "undefined") {
      lastFocusedRef.current = document.activeElement as HTMLElement | null;
    }
    if (serviceName && SERVICE_DROPDOWN_OPTIONS.includes(serviceName)) {
      setSelectedService(serviceName);
    }
    setIsOpen(true);
  }, []);

  const closeBooking = useCallback(() => {
    setIsOpen(false);
    requestAnimationFrame(() => {
      lastFocusedRef.current?.focus?.();
    });
  }, []);

  useEffect(() => {
    if (!isOpen) return;
    const prevOverflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";

    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape") {
        closeBooking();
      }
    };
    window.addEventListener("keydown", handleKeyDown);
    return () => {
      document.body.style.overflow = prevOverflow;
      window.removeEventListener("keydown", handleKeyDown);
    };
  }, [isOpen, closeBooking]);

  return (
    <BookingContext.Provider
      value={{ isOpen, selectedService, openBooking, closeBooking }}
    >
      <MotionConfig reducedMotion="user">
        <LazyMotion features={domAnimation}>
          {children}
          <AppointmentModal
            isOpen={isOpen}
            selectedService={selectedService}
            onClose={closeBooking}
          />
        </LazyMotion>
      </MotionConfig>
    </BookingContext.Provider>
  );
}

interface BookingFormProps {
  defaultService?: string;
  compact?: boolean;
  onSuccess?: () => void;
}

export function BookingForm({
  defaultService,
  compact = false,
  onSuccess,
}: BookingFormProps) {
  const formId = useId();
  const [name, setName] = useState("");
  const [phone, setPhone] = useState("");
  const [service, setService] = useState(
    defaultService || SERVICE_DROPDOWN_OPTIONS[0]
  );
  const [date, setDate] = useState("");
  const [slot, setSlot] = useState<string>(APPOINTMENT_SLOTS[0]);
  const [notes, setNotes] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [submitted, setSubmitted] = useState(false);

  const isSundaySelected = (() => {
    if (!date) return false;
    const parsed = new Date(`${date}T00:00:00`);
    return !Number.isNaN(parsed.getTime()) && parsed.getDay() === 0;
  })();

  const buildWhatsappHref = () => {
    const lines = [
      "Hello Dr. Jaya Mariam Samuel & Team,",
      "I would like to book an appointment at Porunnolil Pala Dental Clinic & Implants.",
      name.trim() ? `Patient Name: ${name.trim()}` : null,
      phone.trim() ? `Phone: ${phone.trim()}` : null,
      `Treatment: ${service}`,
      date ? `Preferred Date: ${date}` : null,
      `Preferred Slot: ${slot}`,
      notes.trim() ? `Notes: ${notes.trim()}` : null,
    ].filter(Boolean);
    return `${CLINIC_INFO.whatsappBaseUrl}?text=${encodeURIComponent(
      lines.join("\n")
    )}`;
  };

  const handleSubmit = (event: React.FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    if (!name.trim()) {
      setError("Please enter the patient's full name.");
      return;
    }
    if (!phone.trim() || phone.replace(/\D/g, "").length < 7) {
      setError("Please enter a valid phone or WhatsApp number.");
      return;
    }
    if (!date) {
      setError("Please select your preferred appointment date.");
      return;
    }
    if (isSundaySelected) {
      setError(
        "The clinic is closed on Sundays. Please choose Monday through Saturday (9:30 AM – 6:00 PM)."
      );
      return;
    }
    setError(null);
    setSubmitted(true);
    onSuccess?.();
  };

  if (submitted) {
    return (
      <div
        className="rounded-2xl border border-[#B7DDD4] bg-[#EBF5F2]/75 p-6 text-left"
        role="status"
        aria-live="polite"
      >
        <div className="flex items-start gap-3">
          <CheckCircle2
            className="mt-0.5 h-6 w-6 shrink-0 text-[#135D54]"
            aria-hidden="true"
          />
          <div className="space-y-2">
            <h3 className="font-display text-lg font-bold text-[#2B1B12]">
              Appointment Request Ready
            </h3>
            <p className="text-sm leading-relaxed text-[#574338]">
              Thank you, <strong className="text-[#2B1B12]">{name}</strong>. Your
              preferred slot for{" "}
              <strong className="text-[#2B1B12]">{service}</strong> on{" "}
              <strong className="text-[#2B1B12]">{date}</strong> ({slot}) is
              formatted for instant clinic confirmation.
            </p>
            <div className="flex flex-wrap gap-3 pt-2">
              <a
                href={buildWhatsappHref()}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex min-h-[44px] items-center justify-center gap-2 rounded-xl bg-[#135D54] px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-[#0F4942]"
              >
                <MessageCircle className="h-4 w-4" aria-hidden="true" />
                Confirm via WhatsApp
              </a>
              <a
                href={CLINIC_INFO.phoneHref}
                className="inline-flex min-h-[44px] items-center justify-center gap-2 rounded-xl border border-[#8C4A1C] bg-white px-4 py-2.5 text-sm font-semibold text-[#8C4A1C] transition hover:bg-[#FAF7F4]"
              >
                <Phone className="h-4 w-4" aria-hidden="true" />
                Call {CLINIC_INFO.phoneDisplay}
              </a>
              <button
                type="button"
                onClick={() => setSubmitted(false)}
                className="inline-flex min-h-[44px] items-center justify-center px-3 py-2 text-sm font-medium text-[#574338] underline underline-offset-4 hover:text-[#2B1B12]"
              >
                Edit Details
              </button>
            </div>
          </div>
        </div>
      </div>
    );
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-4" noValidate>
      {error ? (
        <div
          role="alert"
          className="rounded-xl border border-[#D9826C] bg-[#FDF2EF] px-4 py-3 text-sm font-medium text-[#8C2D19]"
        >
          {error}
        </div>
      ) : null}

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
        <div>
          <label
            htmlFor={`${formId}-name`}
            className="mb-1.5 block text-sm font-semibold text-[#2B1B12]"
          >
            Patient Name <span className="text-[#8C4A1C]">*</span>
          </label>
          <input
            id={`${formId}-name`}
            name="name"
            type="text"
            required
            autoComplete="name"
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="e.g., Thomas Mathew"
            className="w-full rounded-xl border border-[#DECFC2] bg-white px-3.5 py-2.5 text-sm text-[#2B1B12] placeholder:text-[#7D685C] focus:border-[#8C4A1C] focus:outline-2 focus:outline-offset-0 focus:outline-[#8C4A1C]"
          />
        </div>

        <div>
          <label
            htmlFor={`${formId}-phone`}
            className="mb-1.5 block text-sm font-semibold text-[#2B1B12]"
          >
            Phone / WhatsApp <span className="text-[#8C4A1C]">*</span>
          </label>
          <input
            id={`${formId}-phone`}
            name="phone"
            type="tel"
            required
            autoComplete="tel"
            value={phone}
            onChange={(e) => setPhone(e.target.value)}
            placeholder="+91 98XXXXXXXX"
            className="w-full rounded-xl border border-[#DECFC2] bg-white px-3.5 py-2.5 text-sm text-[#2B1B12] placeholder:text-[#7D685C] focus:border-[#8C4A1C] focus:outline-2 focus:outline-offset-0 focus:outline-[#8C4A1C]"
          />
        </div>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
        <div>
          <label
            htmlFor={`${formId}-service`}
            className="mb-1.5 block text-sm font-semibold text-[#2B1B12]"
          >
            Treatment / Service
          </label>
          <select
            id={`${formId}-service`}
            name="service"
            value={service}
            onChange={(e) => setService(e.target.value)}
            className="w-full rounded-xl border border-[#DECFC2] bg-white px-3.5 py-2.5 text-sm text-[#2B1B12] focus:border-[#8C4A1C] focus:outline-2 focus:outline-offset-0 focus:outline-[#8C4A1C]"
          >
            {SERVICE_DROPDOWN_OPTIONS.map((option) => (
              <option key={option} value={option}>
                {option}
              </option>
            ))}
          </select>
        </div>

        <div>
          <label
            htmlFor={`${formId}-date`}
            className="mb-1.5 flex items-center gap-1.5 text-sm font-semibold text-[#2B1B12]"
          >
            <Calendar className="h-3.5 w-3.5 text-[#8C4A1C]" aria-hidden="true" />
            Preferred Date <span className="text-[#8C4A1C]">*</span>
          </label>
          <input
            id={`${formId}-date`}
            name="date"
            type="date"
            required
            min="2026-12-26"
            value={date}
            onChange={(e) => setDate(e.target.value)}
            className="w-full rounded-xl border border-[#DECFC2] bg-white px-3.5 py-2.5 text-sm text-[#2B1B12] focus:border-[#8C4A1C] focus:outline-2 focus:outline-offset-0 focus:outline-[#8C4A1C]"
          />
          {isSundaySelected ? (
            <p className="mt-1 text-xs font-medium text-[#8C2D19]">
              Closed on Sundays. Please pick Mon–Sat.
            </p>
          ) : null}
        </div>
      </div>

      <fieldset>
        <legend className="mb-2 flex items-center gap-1.5 text-sm font-semibold text-[#2B1B12]">
          <Clock className="h-3.5 w-3.5 text-[#8C4A1C]" aria-hidden="true" />
          Available Time Slot (Mon–Sat, 9:30 AM – 6:00 PM)
        </legend>
        <div className="grid grid-cols-1 gap-2 sm:grid-cols-2">
          {APPOINTMENT_SLOTS.map((timeSlot) => {
            const active = slot === timeSlot;
            return (
              <button
                key={timeSlot}
                type="button"
                aria-pressed={active}
                onClick={() => setSlot(timeSlot)}
                className={`min-h-[42px] rounded-xl border px-3 py-2 text-left text-xs font-semibold transition sm:text-sm ${
                  active
                    ? "border-[#8C4A1C] bg-[#8C4A1C] text-white shadow-xs"
                    : "border-[#DECFC2] bg-[#FAF7F4] text-[#2B1B12] hover:border-[#8C4A1C]/60 hover:bg-white"
                }`}
              >
                {timeSlot}
              </button>
            );
          })}
        </div>
      </fieldset>

      {!compact ? (
        <div>
          <label
            htmlFor={`${formId}-notes`}
            className="mb-1.5 block text-sm font-semibold text-[#2B1B12]"
          >
            Symptoms or NRI Travel Dates{" "}
            <span className="font-normal text-[#6B5346]">(Optional)</span>
          </label>
          <textarea
            id={`${formId}-notes`}
            name="notes"
            rows={2}
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            placeholder="Share tooth concern, wheelchair assistance request, or your Kerala visit dates..."
            className="w-full rounded-xl border border-[#DECFC2] bg-white px-3.5 py-2.5 text-sm text-[#2B1B12] placeholder:text-[#7D685C] focus:border-[#8C4A1C] focus:outline-2 focus:outline-offset-0 focus:outline-[#8C4A1C]"
          />
        </div>
      ) : null}

      <div className="flex flex-col gap-3 pt-1 sm:flex-row">
        <button
          type="submit"
          className="inline-flex min-h-[48px] flex-1 items-center justify-center rounded-xl bg-[#8C4A1C] px-5 py-3 text-sm font-semibold text-white shadow-sm transition hover:bg-[#733B14]"
        >
          Request Appointment
        </button>
        <a
          href={buildWhatsappHref()}
          target="_blank"
          rel="noopener noreferrer"
          className="inline-flex min-h-[48px] items-center justify-center gap-2 rounded-xl border border-[#135D54] bg-[#EBF5F2] px-4 py-3 text-sm font-semibold text-[#135D54] transition hover:bg-[#DCF0EA]"
        >
          <MessageCircle className="h-4 w-4" aria-hidden="true" />
          WhatsApp Handoff
        </a>
      </div>
    </form>
  );
}

function AppointmentModal({
  isOpen,
  selectedService,
  onClose,
}: {
  isOpen: boolean;
  selectedService: string;
  onClose: () => void;
}) {
  const closeButtonRef = useRef<HTMLButtonElement | null>(null);

  useEffect(() => {
    if (isOpen) {
      requestAnimationFrame(() => {
        closeButtonRef.current?.focus();
      });
    }
  }, [isOpen]);

  return (
    <AnimatePresence>
      {isOpen ? (
        <div
          className="fixed inset-0 z-50 flex items-end justify-center p-0 sm:items-center sm:p-4"
          role="dialog"
          aria-modal="true"
          aria-labelledby="booking-modal-title"
        >
          <m.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            transition={{ duration: 0.2 }}
            onClick={onClose}
            className="fixed inset-0 bg-[#2B1B12]/65 backdrop-blur-xs"
            aria-hidden="true"
          />

          <m.div
            initial={{ opacity: 0, y: 24, scale: 0.98 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: 16, scale: 0.98 }}
            transition={{ duration: 0.22, ease: "easeOut" }}
            className="relative z-10 max-h-[92vh] w-full max-w-xl overflow-y-auto rounded-t-3xl border border-[#EADFD5] bg-[#FAF7F4] p-6 shadow-2xl sm:rounded-3xl sm:p-7"
          >
            <div className="mb-5 flex items-start justify-between gap-4 border-b border-[#EADFD5] pb-4">
              <div>
                <p className="text-xs font-semibold tracking-wider text-[#8C4A1C] uppercase">
                  Porunnolil Pala Dental Clinic &amp; Implants
                </p>
                <h2
                  id="booking-modal-title"
                  className="mt-1 font-display text-xl font-bold text-[#2B1B12] sm:text-2xl"
                >
                  Book Your Dental Appointment
                </h2>
                <p className="mt-1 text-xs text-[#574338] sm:text-sm">
                  {CLINIC_INFO.hoursDisplay} • {CLINIC_INFO.address.shortLabel}
                </p>
              </div>
              <button
                ref={closeButtonRef}
                type="button"
                onClick={onClose}
                aria-label="Close appointment booking dialog"
                className="inline-flex h-10 w-10 shrink-0 items-center justify-center rounded-full border border-[#DECFC2] bg-white text-[#2B1B12] transition hover:bg-[#FAF7F4]"
              >
                <X className="h-5 w-5" aria-hidden="true" />
              </button>
            </div>

            <BookingForm key={selectedService} defaultService={selectedService} compact />
          </m.div>
        </div>
      ) : null}
    </AnimatePresence>
  );
}
