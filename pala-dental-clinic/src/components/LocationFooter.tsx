import {
  Clock,
  ExternalLink,
  Mail,
  MapPin,
  MessageCircle,
  Phone,
} from "lucide-react";
import { CLINIC_INFO } from "@/data/clinic";
import { ClinicLogo } from "./ClinicMark";

export function LocationFooter() {
  const whatsappUrl = `${CLINIC_INFO.whatsappBaseUrl}?text=${encodeURIComponent(
    "Hello, I would like directions or an appointment at Porunnolil Pala Dental Clinic & Implants."
  )}`;

  return (
    <>
      {/* Location & Map Section */}
      <section
        id="location"
        aria-labelledby="location-heading"
        className="border-t border-[#EADFD5] bg-[#FAF7F4] py-16 sm:py-20"
      >
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid grid-cols-1 items-center gap-8 lg:grid-cols-12">
            <div className="lg:col-span-5">
              <p className="text-xs font-bold tracking-widest text-[#8C4A1C] uppercase">
                Visit Our Clinic
              </p>
              <h2
                id="location-heading"
                className="mt-2 font-display text-2xl font-bold tracking-tight text-[#2B1B12] sm:text-3xl"
              >
                Easy Access in Puthenpallikunnu, Pala
              </h2>
              <p className="mt-3 text-base leading-relaxed text-[#574338]">
                Conveniently situated at{" "}
                <strong className="font-semibold text-[#2B1B12]">
                  {CLINIC_INFO.address.building}
                </strong>{" "}
                with ample on-site parking, a calm air-conditioned waiting area,
                and wheelchair access for senior citizens.
              </p>

              <address className="mt-6 space-y-3 not-italic text-sm text-[#2B1B12]">
                <p className="flex items-start gap-2.5">
                  <MapPin
                    className="mt-0.5 h-4 w-4 shrink-0 text-[#8C4A1C]"
                    aria-hidden="true"
                  />
                  <span>{CLINIC_INFO.address.fullFormatted}</span>
                </p>
                <p className="flex items-center gap-2.5">
                  <Clock
                    className="h-4 w-4 shrink-0 text-[#8C4A1C]"
                    aria-hidden="true"
                  />
                  <span>{CLINIC_INFO.hoursDisplay}</span>
                </p>
                <p className="flex items-center gap-2.5">
                  <Phone
                    className="h-4 w-4 shrink-0 text-[#8C4A1C]"
                    aria-hidden="true"
                  />
                  <a
                    href={CLINIC_INFO.phoneHref}
                    className="font-semibold text-[#8C4A1C] underline underline-offset-4 hover:text-[#733B14]"
                  >
                    {CLINIC_INFO.phoneDisplay}
                  </a>
                </p>
                <p className="flex items-center gap-2.5">
                  <Mail
                    className="h-4 w-4 shrink-0 text-[#8C4A1C]"
                    aria-hidden="true"
                  />
                  <a
                    href={CLINIC_INFO.emailHref}
                    className="font-semibold text-[#8C4A1C] underline underline-offset-4 hover:text-[#733B14]"
                  >
                    {CLINIC_INFO.email}
                  </a>
                </p>
              </address>

              <div className="mt-6 flex flex-wrap gap-3">
                <a
                  href={CLINIC_INFO.mapsSearchUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex min-h-[46px] items-center gap-2 rounded-xl bg-[#8C4A1C] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[#733B14]"
                >
                  <span>Open in Google Maps</span>
                  <ExternalLink className="h-4 w-4" aria-hidden="true" />
                </a>
                <a
                  href={whatsappUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex min-h-[46px] items-center gap-2 rounded-xl border border-[#135D54] bg-[#EBF5F2] px-5 py-3 text-sm font-semibold text-[#135D54] transition hover:bg-[#DCF0EA]"
                >
                  <MessageCircle className="h-4 w-4" aria-hidden="true" />
                  <span>WhatsApp Directions</span>
                </a>
              </div>
            </div>

            <div className="lg:col-span-7">
              <div className="overflow-hidden rounded-3xl border border-[#DECFC2] bg-white p-2 shadow-sm">
                <div className="aspect-[16/10] w-full overflow-hidden rounded-2xl bg-[#EFE7DF]">
                  <iframe
                    title="Google Map location for Porunnolil Pala Dental Clinic & Implants, San Geo Complex, Puthenpallikunnu, Pala, Kottayam"
                    src={CLINIC_INFO.mapsEmbedUrl}
                    width="800"
                    height="500"
                    loading="lazy"
                    referrerPolicy="no-referrer-when-downgrade"
                    className="h-full w-full border-0"
                  />
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="bg-[#2B1B12] pt-14 pb-28 text-[#EFE4DA] md:pb-12">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid grid-cols-1 gap-10 border-b border-[#4D3425] pb-12 sm:grid-cols-2 lg:grid-cols-4">
            <div>
              <a
                href="#top"
                aria-label="Back to top — Porunnolil Pala Dental Clinic & Implants"
                className="inline-block"
              >
                <ClinicLogo dark />
              </a>
              <p className="mt-4 text-sm leading-relaxed text-[#E2D3C6]">
                {CLINIC_INFO.tagline}. Led by Dr. Jaya Mariam Samuel (BDS, MDS,
                MICOI) in Puthenpallikunnu, Pala.
              </p>
            </div>

            <div>
              <h3 className="font-display text-sm font-bold tracking-wider text-[#F3D7AD] uppercase">
                Quick Links
              </h3>
              <ul className="mt-4 space-y-2.5 text-sm">
                <li>
                  <a href="#about" className="transition hover:text-white">
                    About Dr. Jaya Mariam Samuel
                  </a>
                </li>
                <li>
                  <a href="#treatments" className="transition hover:text-white">
                    All 14 Dental Treatments
                  </a>
                </li>
                <li>
                  <a href="#nri-care" className="transition hover:text-white">
                    NRI Fast-Track Dental Care
                  </a>
                </li>
                <li>
                  <a href="#testimonials" className="transition hover:text-white">
                    Patient Testimonials
                  </a>
                </li>
                <li>
                  <a href="#faq" className="transition hover:text-white">
                    Frequently Asked Questions
                  </a>
                </li>
                <li>
                  <a href="#appointment" className="transition hover:text-white">
                    Book an Appointment
                  </a>
                </li>
              </ul>
            </div>

            <div>
              <h3 className="font-display text-sm font-bold tracking-wider text-[#F3D7AD] uppercase">
                Key Specialties
              </h3>
              <ul className="mt-4 space-y-2.5 text-sm">
                <li>
                  <a href="#treatments" className="transition hover:text-white">
                    Implantology &amp; Oral Surgery
                  </a>
                </li>
                <li>
                  <a href="#treatments" className="transition hover:text-white">
                    Clear Aligners (Invisalign) &amp; Braces
                  </a>
                </li>
                <li>
                  <a href="#treatments" className="transition hover:text-white">
                    Pain-Free Root Canal &amp; Crowns
                  </a>
                </li>
                <li>
                  <a href="#treatments" className="transition hover:text-white">
                    Porcelain Veneers &amp; Lumineers
                  </a>
                </li>
                <li>
                  <a href="#treatments" className="transition hover:text-white">
                    Pedodontics &amp; Preventive Care
                  </a>
                </li>
                <li>
                  <a href="#treatments" className="transition hover:text-white">
                    Facial Hair Transplant
                  </a>
                </li>
              </ul>
            </div>

            <div>
              <h3 className="font-display text-sm font-bold tracking-wider text-[#F3D7AD] uppercase">
                Connect &amp; Visit
              </h3>
              <ul className="mt-4 space-y-2.5 text-sm">
                <li>
                  <a
                    href={CLINIC_INFO.phoneHref}
                    className="inline-flex items-center gap-2 font-semibold text-white transition hover:text-[#F3D7AD]"
                  >
                    <Phone className="h-4 w-4 text-[#C69249]" aria-hidden="true" />
                    <span>Call {CLINIC_INFO.phoneDisplay}</span>
                  </a>
                </li>
                <li>
                  <a
                    href={whatsappUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-flex items-center gap-2 transition hover:text-white"
                  >
                    <MessageCircle
                      className="h-4 w-4 text-[#C69249]"
                      aria-hidden="true"
                    />
                    <span>WhatsApp Consultation</span>
                  </a>
                </li>
                <li>
                  <a
                    href={CLINIC_INFO.emailHref}
                    className="inline-flex items-center gap-2 transition hover:text-white"
                  >
                    <Mail className="h-4 w-4 text-[#C69249]" aria-hidden="true" />
                    <span>{CLINIC_INFO.email}</span>
                  </a>
                </li>
                <li>
                  <a
                    href={CLINIC_INFO.mapsSearchUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-flex items-center gap-2 transition hover:text-white"
                  >
                    <MapPin
                      className="h-4 w-4 text-[#C69249]"
                      aria-hidden="true"
                    />
                    <span>Google Maps Directions</span>
                  </a>
                </li>
              </ul>
              <p className="mt-4 text-xs text-[#D5C3B3]">
                {CLINIC_INFO.address.fullFormatted}
              </p>
            </div>
          </div>

          <div className="mt-8 flex flex-col items-start justify-between gap-4 text-xs text-[#D5C3B3] sm:flex-row sm:items-center">
            <p>{CLINIC_INFO.copyright}</p>
            <p>
              {CLINIC_INFO.hoursDisplay} • {CLINIC_INFO.closedDay}
            </p>
          </div>
        </div>
      </footer>
    </>
  );
}
