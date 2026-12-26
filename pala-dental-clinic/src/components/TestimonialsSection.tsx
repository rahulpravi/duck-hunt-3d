import { Quote, Star } from "lucide-react";
import { TESTIMONIALS } from "@/data/clinic";

export function TestimonialsSection() {
  return (
    <section
      id="testimonials"
      aria-labelledby="testimonials-heading"
      className="bg-white py-16 sm:py-20 lg:py-24"
    >
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="mx-auto max-w-2xl text-center">
          <p className="text-xs font-bold tracking-widest text-[#8C4A1C] uppercase">
            Verified Patient Stories
          </p>
          <h2
            id="testimonials-heading"
            className="mt-2 font-display text-2xl font-bold tracking-tight text-[#2B1B12] sm:text-4xl"
          >
            Trusted by Families in Pala &amp; Visiting NRIs Worldwide
          </h2>
          <p className="mt-3 text-base text-[#574338]">
            Hear directly from patients who experienced pain-free dentistry,
            clear communication, and international-standard care.
          </p>
        </div>

        <div className="mt-11 grid grid-cols-1 gap-6 md:grid-cols-3">
          {TESTIMONIALS.map((review) => (
            <article
              key={review.id}
              className="flex h-full flex-col justify-between rounded-2xl border border-[#EADFD5] bg-[#FAF7F4] p-6 shadow-xs"
            >
              <div>
                <div className="flex items-center justify-between gap-2">
                  <div
                    className="flex items-center gap-1"
                    aria-label={`${review.rating} out of 5 stars`}
                  >
                    {Array.from({ length: review.rating }).map((_, idx) => (
                      <Star
                        key={idx}
                        className="h-4 w-4 fill-[#C69249] text-[#C69249]"
                        aria-hidden="true"
                      />
                    ))}
                  </div>
                  {review.badge ? (
                    <span className="rounded-full bg-[#EBF5F2] px-2.5 py-0.5 text-[11px] font-semibold text-[#135D54]">
                      {review.badge}
                    </span>
                  ) : null}
                </div>

                <Quote
                  className="mt-4 h-6 w-6 text-[#C69249]"
                  aria-hidden="true"
                />

                <blockquote className="mt-3 text-sm leading-relaxed text-[#3D291E]">
                  &ldquo;{review.quote}&rdquo;
                </blockquote>
              </div>

              <footer className="mt-6 border-t border-[#DECFC2]/80 pt-4">
                <p className="font-display text-sm font-bold text-[#2B1B12]">
                  {review.name}
                </p>
                <p className="text-xs font-medium text-[#733B14]">
                  {review.location} • {review.treatment}
                </p>
              </footer>
            </article>
          ))}
        </div>
      </div>
    </section>
  );
}
