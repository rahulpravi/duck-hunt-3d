import { Accessibility, Car, Clock, Mail, MapPin, Phone, Wind } from "lucide-react";
import { CLINIC_INFO } from "@/data/clinic";
import { BookingForm } from "./BookingContext";

export function AppointmentSection() {
  return (
    <section
      id="appointment"
      aria-labelledby="appointment-heading"
      className="border-t border-[#EADFD5] bg-white py-16 sm:py-20 lg:py-24"
    >
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 gap-10 lg:grid-cols-12 lg:gap-12">
          {/* Left Clinic Details Column */}
          <div className="lg:col-span-5">
            <p className="text-xs font-bold tracking-widest text-[#8C4A1C] uppercase">
              Schedule Your Visit
            </p>
            <h2
              id="appointment-heading"
              className="mt-2 font-display text-2xl font-bold tracking-tight text-[#2B1B12] sm:text-4xl"
            >
              Book an Appointment at Pala Dental Clinic
            </h2>
            <p className="mt-3.5 text-base leading-relaxed text-[#574338]">
              Select your preferred treatment, date, and clinic slot. You can
              confirm online or send your appointment summary directly via
              WhatsApp for fast coordination.
            </p>

            <div className="mt-7 space-y-4 rounded-2xl border border-[#EADFD5] bg-[#FAF7F4] p-6">
              <div className="flex items-start gap-3">
                <Clock
                  className="mt-0.5 h-5 w-5 shrink-0 text-[#8C4A1C]"
                  aria-hidden="true"
                />
                <div>
                  <p className="text-sm font-bold text-[#2B1B12]">
                    Clinic Timings
                  </p>
                  <p className="text-sm text-[#574338]">
                    {CLINIC_INFO.hoursDisplay} ({CLINIC_INFO.closedDay})
                  </p>
                </div>
              </div>

              <div className="flex items-start gap-3">
                <Phone
                  className="mt-0.5 h-5 w-5 shrink-0 text-[#8C4A1C]"
                  aria-hidden="true"
                />
                <div>
                  <p className="text-sm font-bold text-[#2B1B12]">
                    Phone &amp; WhatsApp
                  </p>
                  <a
                    href={CLINIC_INFO.phoneHref}
                    className="text-sm font-semibold text-[#8C4A1C] underline underline-offset-4 hover:text-[#733B14]"
                  >
                    {CLINIC_INFO.phoneDisplay}
                  </a>
                </div>
              </div>

              <div className="flex items-start gap-3">
                <Mail
                  className="mt-0.5 h-5 w-5 shrink-0 text-[#8C4A1C]"
                  aria-hidden="true"
                />
                <div>
                  <p className="text-sm font-bold text-[#2B1B12]">Email</p>
                  <a
                    href={CLINIC_INFO.emailHref}
                    className="text-sm font-semibold text-[#8C4A1C] underline underline-offset-4 hover:text-[#733B14]"
                  >
                    {CLINIC_INFO.email}
                  </a>
                </div>
              </div>

              <div className="flex items-start gap-3">
                <MapPin
                  className="mt-0.5 h-5 w-5 shrink-0 text-[#8C4A1C]"
                  aria-hidden="true"
                />
                <div>
                  <p className="text-sm font-bold text-[#2B1B12]">Address</p>
                  <p className="text-sm text-[#574338]">
                    {CLINIC_INFO.address.fullFormatted}
                  </p>
                </div>
              </div>

              <div className="border-t border-[#DECFC2] pt-4">
                <p className="mb-2.5 text-xs font-bold tracking-wider text-[#733B14] uppercase">
                  Patient Comfort &amp; Accessibility
                </p>
                <div className="flex flex-wrap gap-2">
                  <span className="inline-flex items-center gap-1.5 rounded-full bg-white px-3 py-1 text-xs font-semibold text-[#2B1B12]">
                    <Car className="h-3.5 w-3.5 text-[#8C4A1C]" aria-hidden="true" />
                    Ample Parking
                  </span>
                  <span className="inline-flex items-center gap-1.5 rounded-full bg-white px-3 py-1 text-xs font-semibold text-[#2B1B12]">
                    <Wind className="h-3.5 w-3.5 text-[#135D54]" aria-hidden="true" />
                    AC Waiting Area
                  </span>
                  <span className="inline-flex items-center gap-1.5 rounded-full bg-white px-3 py-1 text-xs font-semibold text-[#2B1B12]">
                    <Accessibility
                      className="h-3.5 w-3.5 text-[#8C4A1C]"
                      aria-hidden="true"
                    />
                    Wheelchair Accessible
                  </span>
                </div>
              </div>
            </div>
          </div>

          {/* Right Form Column */}
          <div className="lg:col-span-7">
            <div className="rounded-3xl border border-[#EADFD5] bg-[#FAF7F4] p-6 shadow-sm sm:p-8">
              <BookingForm />
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
