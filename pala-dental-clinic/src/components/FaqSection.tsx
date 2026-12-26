import { Plus } from "lucide-react";
import { FAQS } from "@/data/clinic";

export function FaqSection() {
  return (
    <section
      id="faq"
      aria-labelledby="faq-heading"
      className="border-t border-[#EADFD5] bg-[#FAF7F4] py-16 sm:py-20"
    >
      <div className="mx-auto max-w-4xl px-4 sm:px-6 lg:px-8">
        <div className="text-center">
          <p className="text-xs font-bold tracking-widest text-[#8C4A1C] uppercase">
            Patient Questions Answered
          </p>
          <h2
            id="faq-heading"
            className="mt-2 font-display text-2xl font-bold tracking-tight text-[#2B1B12] sm:text-4xl"
          >
            Frequently Asked Questions
          </h2>
          <p className="mt-3 text-base text-[#574338]">
            Clear answers about pain-free procedures, NRI implant scheduling,
            clinic timings, and senior accessibility in Pala.
          </p>
        </div>

        <div className="mt-10 space-y-3">
          {FAQS.map((item, idx) => (
            <details
              key={item.id}
              data-faq
              open={idx === 0}
              className="group rounded-2xl border border-[#EADFD5] bg-white px-5 py-4 transition open:border-[#C69249] open:shadow-sm sm:px-6"
            >
              <summary className="flex cursor-pointer items-center justify-between gap-4 py-1 font-display text-base font-bold text-[#2B1B12] select-none sm:text-lg">
                <span>{item.question}</span>
                <span
                  aria-hidden="true"
                  className="inline-flex h-8 w-8 shrink-0 items-center justify-center rounded-full border border-[#DECFC2] bg-[#FAF7F4] text-[#8C4A1C] transition-transform duration-200 group-open:rotate-45 group-open:bg-[#8C4A1C] group-open:text-white"
                >
                  <Plus className="h-4 w-4" />
                </span>
              </summary>
              <p className="mt-3 border-t border-[#EADFD5]/70 pt-3 text-sm leading-relaxed text-[#574338] sm:text-base">
                {item.answer}
              </p>
            </details>
          ))}
        </div>
      </div>
    </section>
  );
}
