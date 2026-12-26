"use client";

import React, { useRef, useState } from "react";
import { AnimatePresence, m } from "framer-motion";
import {
  Activity,
  ArrowRight,
  Baby,
  Droplets,
  HeartHandshake,
  Layers,
  Moon,
  ScanLine,
  Scissors,
  ShieldCheck,
  Smile,
  Sparkles,
  Stethoscope,
  UserCheck,
  Wand2,
} from "lucide-react";
import {
  TREATMENTS,
  TREATMENT_CATEGORIES,
  type TreatmentCategoryId,
  type TreatmentItem,
} from "@/data/clinic";
import { useBooking } from "./BookingContext";

const ICON_MAP = {
  Sparkles,
  ShieldCheck,
  HeartHandshake,
  Smile,
  ScanLine,
  Stethoscope,
  Baby,
  Droplets,
  Activity,
  Layers,
  Wand2,
  Scissors,
  Moon,
  UserCheck,
} as const;

export function TreatmentsSection() {
  const [activeCategory, setActiveCategory] =
    useState<TreatmentCategoryId>("all");
  const { openBooking } = useBooking();
  const tabRefs = useRef<(HTMLButtonElement | null)[]>([]);

  const handleTabKeyDown = (
    event: React.KeyboardEvent<HTMLButtonElement>,
    index: number
  ) => {
    const count = TREATMENT_CATEGORIES.length;
    let nextIndex: number | null = null;
    if (event.key === "ArrowRight") nextIndex = (index + 1) % count;
    else if (event.key === "ArrowLeft") nextIndex = (index - 1 + count) % count;
    else if (event.key === "Home") nextIndex = 0;
    else if (event.key === "End") nextIndex = count - 1;

    if (nextIndex !== null) {
      event.preventDefault();
      const targetCategory = TREATMENT_CATEGORIES[nextIndex];
      setActiveCategory(targetCategory.id);
      tabRefs.current[nextIndex]?.focus();
    }
  };

  const visibleTreatments: TreatmentItem[] =
    activeCategory === "all"
      ? TREATMENTS
      : TREATMENTS.filter((item) => item.categoryId === activeCategory);

  return (
    <section
      id="treatments"
      aria-labelledby="treatments-heading"
      className="bg-white py-16 sm:py-20 lg:py-24"
    >
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="mx-auto max-w-3xl text-center">
          <p className="text-xs font-bold tracking-widest text-[#8C4A1C] uppercase">
            14 Super Speciality Services
          </p>
          <h2
            id="treatments-heading"
            className="mt-2 font-display text-2xl font-bold tracking-tight text-[#2B1B12] sm:text-4xl"
          >
            Comprehensive Dental &amp; Aesthetic Treatments in Pala
          </h2>
          <p className="mt-3 text-base text-[#574338]">
            Explore our complete range of painless restorative, implant,
            cosmetic, pediatric, and maxillofacial care tailored for all ages.
          </p>
        </div>

        {/* Category Tabs */}
        <div
          role="tablist"
          aria-label="Treatment categories"
          className="mt-9 flex flex-wrap items-center justify-center gap-2"
        >
          {TREATMENT_CATEGORIES.map((category, index) => {
            const isSelected = activeCategory === category.id;
            return (
              <button
                key={category.id}
                ref={(el) => {
                  tabRefs.current[index] = el;
                }}
                type="button"
                role="tab"
                tabIndex={isSelected ? 0 : -1}
                aria-selected={isSelected}
                aria-controls="treatments-panel"
                onClick={() => setActiveCategory(category.id)}
                onKeyDown={(e) => handleTabKeyDown(e, index)}
                className={`inline-flex min-h-[42px] items-center gap-2 rounded-full border px-4 py-2 text-xs font-semibold transition sm:text-sm ${
                  isSelected
                    ? "border-[#8C4A1C] bg-[#8C4A1C] text-white shadow-xs"
                    : "border-[#DECFC2] bg-[#FAF7F4] text-[#2B1B12] hover:border-[#8C4A1C]/60 hover:bg-white"
                }`}
              >
                <span>{category.label}</span>
                <span
                  className={`rounded-full px-2 py-0.5 text-[11px] font-bold ${
                    isSelected
                      ? "bg-white/20 text-white"
                      : "bg-white text-[#733B14]"
                  }`}
                >
                  {category.count}
                </span>
              </button>
            );
          })}
        </div>

        {/* Uniform Treatment Cards Grid */}
        <div
          id="treatments-panel"
          role="tabpanel"
          className="mt-9 grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-3"
        >
          <AnimatePresence mode="popLayout" initial={false}>
            {visibleTreatments.map((item) => {
              const Icon = ICON_MAP[item.iconName];
              return (
                <m.article
                  key={item.id}
                  layout
                  initial={{ opacity: 0, y: 10 }}
                  animate={{ opacity: 1, y: 0 }}
                  exit={{ opacity: 0, scale: 0.98 }}
                  transition={{ duration: 0.18 }}
                  className="flex h-full flex-col justify-between rounded-2xl border border-[#EADFD5] bg-[#FAF7F4]/65 p-6 transition hover:border-[#C69249] hover:bg-white hover:shadow-md hover:shadow-[#2B1B12]/5"
                >
                  <div>
                    <div className="flex items-start justify-between gap-3">
                      <span className="inline-flex h-11 w-11 shrink-0 items-center justify-center rounded-xl border border-[#C69249]/35 bg-white text-[#8C4A1C]">
                        <Icon className="h-5 w-5" aria-hidden="true" />
                      </span>
                      {item.highlight ? (
                        <span className="rounded-full bg-[#EBF5F2] px-2.5 py-1 text-[11px] font-semibold text-[#135D54]">
                          {item.highlight}
                        </span>
                      ) : (
                        <span className="rounded-full bg-white px-2.5 py-1 text-[11px] font-medium text-[#733B14]">
                          {item.categoryLabel}
                        </span>
                      )}
                    </div>

                    <h3 className="mt-4 font-display text-lg font-bold text-[#2B1B12]">
                      {item.name}
                    </h3>
                    <p className="mt-2 line-clamp-3 text-sm leading-relaxed text-[#574338]">
                      {item.description}
                    </p>
                  </div>

                  <div className="mt-5 border-t border-[#EADFD5]/80 pt-4">
                    <button
                      type="button"
                      onClick={() => openBooking(item.name)}
                      className="inline-flex min-h-[38px] items-center gap-1.5 text-sm font-semibold text-[#8C4A1C] transition hover:text-[#733B14]"
                    >
                      <span>Book Consultation</span>
                      <ArrowRight className="h-4 w-4" aria-hidden="true" />
                    </button>
                  </div>
                </m.article>
              );
            })}
          </AnimatePresence>
        </div>
      </div>
    </section>
  );
}
