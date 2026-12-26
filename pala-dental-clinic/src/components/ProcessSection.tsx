import { PROCESS_STEPS } from "@/data/clinic";

export function ProcessSection() {
  return (
    <section
      id="process"
      aria-labelledby="process-heading"
      className="border-y border-[#EADFD5] bg-[#FAF7F4] py-16 sm:py-20"
    >
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="mx-auto max-w-2xl text-center">
          <p className="text-xs font-bold tracking-widest text-[#8C4A1C] uppercase">
            How It Works
          </p>
          <h2
            id="process-heading"
            className="mt-2 font-display text-2xl font-bold tracking-tight text-[#2B1B12] sm:text-4xl"
          >
            From First Visit to a Confident Smile in 4 Simple Steps
          </h2>
        </div>

        <ol className="relative mt-11 grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-4">
          {PROCESS_STEPS.map((item, idx) => (
            <li
              key={item.step}
              className="relative flex flex-col rounded-2xl border border-[#EADFD5] bg-white p-6 shadow-xs"
            >
              <div className="flex items-center justify-between">
                <span className="inline-flex h-11 w-11 items-center justify-center rounded-xl bg-[#8C4A1C] font-display text-sm font-bold text-white">
                  {item.step}
                </span>
                {idx < PROCESS_STEPS.length - 1 ? (
                  <span
                    aria-hidden="true"
                    className="hidden h-px flex-1 bg-gradient-to-r from-[#C69249]/60 to-transparent ml-4 lg:block"
                  />
                ) : null}
              </div>

              <h3 className="mt-5 font-display text-lg font-bold text-[#2B1B12]">
                {item.title}
              </h3>
              <p className="mt-2 text-sm leading-relaxed text-[#574338]">
                {item.description}
              </p>
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}
