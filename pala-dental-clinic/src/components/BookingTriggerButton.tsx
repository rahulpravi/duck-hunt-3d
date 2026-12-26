"use client";

import React from "react";
import { useBooking } from "./BookingContext";

interface BookingTriggerButtonProps {
  serviceName?: string;
  className?: string;
  children: React.ReactNode;
}

export function BookingTriggerButton({
  serviceName,
  className,
  children,
}: BookingTriggerButtonProps) {
  const { openBooking } = useBooking();

  return (
    <button
      type="button"
      onClick={() => openBooking(serviceName)}
      className={className}
    >
      {children}
    </button>
  );
}
