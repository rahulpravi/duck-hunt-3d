export type TreatmentCategoryId =
  | "all"
  | "implants-surgery"
  | "cosmetic-aligners"
  | "general-preventive"
  | "specialised-aesthetic";

export interface TreatmentItem {
  id: string;
  name: string;
  categoryId: Exclude<TreatmentCategoryId, "all">;
  categoryLabel: string;
  description: string;
  highlight?: string;
  iconName:
    | "Sparkles"
    | "ShieldCheck"
    | "HeartHandshake"
    | "Smile"
    | "ScanLine"
    | "Stethoscope"
    | "Baby"
    | "Droplets"
    | "Activity"
    | "Layers"
    | "Wand2"
    | "Scissors"
    | "Moon"
    | "UserCheck";
}

export interface TreatmentCategory {
  id: TreatmentCategoryId;
  label: string;
  count: number;
}

export interface Testimonial {
  id: string;
  name: string;
  location: string;
  treatment: string;
  rating: number;
  quote: string;
  badge?: string;
}

export interface FaqItem {
  id: string;
  question: string;
  answer: string;
}

export interface ProcessStep {
  step: string;
  title: string;
  description: string;
}

export const CLINIC_INFO = {
  brandFull: "Porunnolil Pala Dental Clinic & Implants",
  brandShort: "Pala Dental Clinic & Implants",
  tagline: "ISO 9001:2015 Certified Super Speciality Centre",
  canonicalUrl: "https://paladentalclinic.com",
  phoneDisplay: "+91 8078353535",
  phoneHref: "tel:+918078353535",
  whatsappNumber: "918078353535",
  whatsappBaseUrl: "https://wa.me/918078353535",
  email: "paladentalclinic@gmail.com",
  emailHref: "mailto:paladentalclinic@gmail.com",
  hoursDisplay: "Monday – Saturday, 9:30 AM – 6:00 PM",
  hoursCompact: "Mon–Sat: 9:30 AM – 6:00 PM",
  closedDay: "Sunday Closed",
  address: {
    building: "San Geo Complex",
    locality: "Puthenpallikunnu",
    city: "Pala",
    district: "Kottayam District",
    state: "Kerala",
    postalCode: "686575",
    country: "India",
    countryCode: "IN",
    shortLabel: "Puthenpallikunnu, Pala",
    fullFormatted:
      "San Geo Complex, Puthenpallikunnu, Pala, Kottayam District, Kerala, Pin: 686575",
  },
  geo: {
    latitude: 9.7148,
    longitude: 76.6795,
  },
  mapsSearchUrl:
    "https://www.google.com/maps/search/?api=1&query=Porunnolil+Pala+Dental+Clinic+%26+Implants+San+Geo+Complex+Puthenpallikunnu+Pala+Kerala+686575",
  mapsEmbedUrl:
    "https://maps.google.com/maps?q=Porunnolil+Pala+Dental+Clinic+San+Geo+Complex+Puthenpallikunnu+Pala+Kerala+686575&t=&z=15&ie=UTF8&iwloc=&output=embed",
  accessibility: [
    "Ample On-Site Parking",
    "Air-Conditioned Waiting Area",
    "Wheelchair Accessible for Elderly Patients",
  ],
  copyright: "© 2026 Pala Dental Clinic & Implants. All rights reserved.",
} as const;

export const DOCTOR_PROFILE = {
  name: "Dr. Jaya Mariam Samuel",
  credentials: "BDS, MDS, MICOI",
  role: "Founder & Chief Dental Surgeon",
  regions: ["USA", "South America", "Europe", "Australia", "Singapore"],
  summary:
    "Internationally exposed across leading dental clinics in the USA, South America, Europe, Australia, and Singapore, Dr. Jaya Mariam Samuel brings global sterilization, clinical protocols, and compassionate precision to Pala.",
  story:
    "Travelling across five continents alongside her merchant navy Captain husband, Dr. Jaya visited dental practices worldwide to study patient ergonomics, infection control, and implant innovations—founding Porunnolil Pala Dental Clinic & Implants to deliver world-class dental care in Kottayam District.",
  highlights: [
    "MDS Specialist & MICOI (International Congress of Oral Implantologists)",
    "Global clinical exposure across 5 continents",
    "Transparent pre-procedure & aftercare guidance",
    "Dedicated fast-track planning for visiting NRIs",
  ],
} as const;

export const TREATMENT_CATEGORIES: TreatmentCategory[] = [
  { id: "all", label: "All Treatments", count: 14 },
  { id: "implants-surgery", label: "Implants & Surgery", count: 3 },
  { id: "cosmetic-aligners", label: "Cosmetic & Aligners", count: 5 },
  { id: "general-preventive", label: "General & Preventive", count: 5 },
  { id: "specialised-aesthetic", label: "Specialised Care", count: 1 },
];

export const TREATMENTS: TreatmentItem[] = [
  {
    id: "implantology",
    name: "Implantology",
    categoryId: "implants-surgery",
    categoryLabel: "Implants & Surgery",
    description:
      "Precision single-tooth and full-arch dental implants built for lifelong stability, with fast-track schedules for visiting NRIs.",
    highlight: "NRI Fast-Track Available",
    iconName: "ShieldCheck",
  },
  {
    id: "oral-maxillofacial-surgery",
    name: "Oral & Maxillofacial Surgery",
    categoryId: "implants-surgery",
    categoryLabel: "Implants & Surgery",
    description:
      "Gentle surgical extractions, impacted wisdom tooth removal, and jaw procedures performed under strict sterile protocols.",
    iconName: "Scissors",
  },
  {
    id: "general-anesthesia-dental",
    name: "General Anesthesia Dental",
    categoryId: "implants-surgery",
    categoryLabel: "Implants & Surgery",
    description:
      "Monitored unconscious dental care ideal for anxious patients, young children, or complex full-mouth procedures in one sitting.",
    iconName: "Moon",
  },
  {
    id: "clear-aligners-invisalign",
    name: "Clear Aligners (Invisalign)",
    categoryId: "cosmetic-aligners",
    categoryLabel: "Cosmetic & Aligners",
    description:
      "Virtually invisible, removable custom trays mapped digitally to straighten teeth discreetly without brackets or wires.",
    highlight: "Discreet Digital Fit",
    iconName: "ScanLine",
  },
  {
    id: "braces-aligners",
    name: "Braces & Aligners",
    categoryId: "cosmetic-aligners",
    categoryLabel: "Cosmetic & Aligners",
    description:
      "Precision metal, ceramic, and self-ligating braces tailored for teens and adults seeking balanced bite alignment.",
    iconName: "Layers",
  },
  {
    id: "porcelain-veneers",
    name: "Porcelain Veneers",
    categoryId: "cosmetic-aligners",
    categoryLabel: "Cosmetic & Aligners",
    description:
      "Hand-crafted ceramic shells that refine tooth contours, close gaps, and brighten stains with lifelike enamel translucency.",
    iconName: "Sparkles",
  },
  {
    id: "lumineers",
    name: "Lumineers",
    categoryId: "cosmetic-aligners",
    categoryLabel: "Cosmetic & Aligners",
    description:
      "Ultra-thin, minimal-prep veneers designed to deliver a luminous smile upgrade while preserving healthy natural tooth structure.",
    iconName: "Wand2",
  },
  {
    id: "cosmetic-dentistry",
    name: "Cosmetic Dentistry",
    categoryId: "cosmetic-aligners",
    categoryLabel: "Cosmetic & Aligners",
    description:
      "Bespoke smile makeovers blending safe teeth whitening, aesthetic bonding, and gum contouring for balanced facial harmony.",
    iconName: "Smile",
  },
  {
    id: "pain-free-root-canal",
    name: "Pain-Free Root Canal",
    categoryId: "general-preventive",
    categoryLabel: "General & Preventive",
    description:
      "Comfortable rotary endodontics with thorough local anesthesia and digital precision to save natural teeth smoothly.",
    highlight: "Patient Favourite",
    iconName: "HeartHandshake",
  },
  {
    id: "prosthodontics-dentures",
    name: "Prosthodontics (Dentures)",
    categoryId: "general-preventive",
    categoryLabel: "General & Preventive",
    description:
      "Custom crowns, ceramic bridges, and comfortable complete or implant-supported dentures engineered for confident chewing.",
    iconName: "Stethoscope",
  },
  {
    id: "periodontics",
    name: "Periodontics",
    categoryId: "general-preventive",
    categoryLabel: "General & Preventive",
    description:
      "Advanced gum therapy addressing bleeding gums, deep cleaning, and periodontal support to safeguard long-term tooth health.",
    iconName: "Activity",
  },
  {
    id: "pedodontics-kids-dentistry",
    name: "Pedodontics (Kids Dentistry)",
    categoryId: "general-preventive",
    categoryLabel: "General & Preventive",
    description:
      "Warm, fear-free dental care for infants, children, and teens focused on gentle cavity prevention and healthy oral habits.",
    iconName: "Baby",
  },
  {
    id: "fluoride-treatments",
    name: "Fluoride Treatments",
    categoryId: "general-preventive",
    categoryLabel: "General & Preventive",
    description:
      "Quick preventive remineralization applications that strengthen tooth enamel, reduce sensitivity, and ward off early decay.",
    iconName: "Droplets",
  },
  {
    id: "facial-hair-transplant",
    name: "Facial Hair Transplant",
    categoryId: "specialised-aesthetic",
    categoryLabel: "Specialised Aesthetic Care",
    description:
      "Precision follicular restoration performed by maxillofacial specialists to naturally enhance beard, mustache, or eyebrow fullness.",
    iconName: "UserCheck",
  },
];

export const PROCESS_STEPS: ProcessStep[] = [
  {
    step: "01",
    title: "Easy Registration",
    description:
      "Share your dental concern online, on WhatsApp, or at our ground-friendly San Geo Complex reception in Puthenpallikunnu.",
  },
  {
    step: "02",
    title: "Book Appointment",
    description:
      "Select a convenient Monday–Saturday slot (9:30 AM – 6:00 PM) with priority fast-track planning for visiting NRIs.",
  },
  {
    step: "03",
    title: "Pain-Free Treatment",
    description:
      "Experience gentle, clearly explained ISO 9001:2015 certified dentistry led by Dr. Jaya Mariam Samuel.",
  },
  {
    step: "04",
    title: "Confident Smile",
    description:
      "Walk out with personalized aftercare guidance and lasting oral comfort for every member of your family.",
  },
];

export const TESTIMONIALS: Testimonial[] = [
  {
    id: "nainan-mathew",
    name: "Nainan Mathew",
    location: "New York, USA",
    treatment: "Dental Implants (NRI Visit)",
    rating: 5,
    badge: "NRI Patient",
    quote:
      "Three weeks ago I visited Pala Dental Clinic for dental implants. Reaching the clinic with ample parking was very convenient, and scheduling an appointment was quick and easy during my short trip from the United States. While implants normally span three months, Dr. Jaya accommodated my timeline without compromising care. There was no pain, the equipment is fully modern, and the standards match what I have experienced in the US at a fraction of the price.",
  },
  {
    id: "riya-zavi",
    name: "Riya Zavi",
    location: "Pala, Kottayam",
    treatment: "General Dental Care",
    rating: 5,
    badge: "Verified Patient",
    quote:
      "The clinic has ample parking space and a calm, air-conditioned waiting area. The doctors are very friendly and explain every single detail clearly before starting any procedure. Truly the best dental clinic in Pala.",
  },
  {
    id: "joseph-k-thomas",
    name: "Joseph K. Thomas",
    location: "Pala, Kottayam",
    treatment: "Family & Restorative Care",
    rating: 5,
    badge: "Family Patient",
    quote:
      "No pain or complications with any of my procedures. Dr. Jaya goes above and beyond to ensure you clearly understand the treatment process and aftercare so there are no future health risks. Very professional—our trusted family dentist in Pala.",
  },
];

export const FAQS: FaqItem[] = [
  {
    id: "faq-rct-pain",
    question: "Are root canal treatments painful at Pala Dental Clinic?",
    answer:
      "No. Dr. Jaya Mariam Samuel uses modern rotary endodontics, gentle numbing protocols, and unhurried chairside care so root canal treatments feel calm and virtually pain-free. Every step is explained clearly before the procedure begins.",
  },
  {
    id: "faq-nri-implants",
    question:
      "Can NRIs complete dental implants during a short visit to Kerala?",
    answer:
      "Yes. We regularly design fast-track treatment plans for NRIs visiting Pala from the USA, Europe, Australia, the Middle East, and Singapore. Share your travel dates via WhatsApp (+91 8078353535) in advance so we can reserve priority clinical slots.",
  },
  {
    id: "faq-timings-access",
    question:
      "What are your clinic timings, parking, and wheelchair accessibility facilities?",
    answer:
      "Porunnolil Pala Dental Clinic & Implants is open Monday through Saturday from 9:30 AM to 6:00 PM (closed Sundays). Located at San Geo Complex, Puthenpallikunnu, the clinic provides ample dedicated parking, an air-conditioned waiting lounge, and wheelchair-friendly access for elderly patients.",
  },
  {
    id: "faq-clear-aligners",
    question: "Do you offer Clear Aligners / Invisalign in Pala?",
    answer:
      "Yes. We provide Clear Aligners (including Invisalign) alongside conventional metal, ceramic, and self-ligating braces. After a clinical bite evaluation, we recommend the option that best suits your teeth, lifestyle, and timeline.",
  },
  {
    id: "faq-doctor-credentials",
    question:
      "What are Dr. Jaya Mariam Samuel's qualifications and global experience?",
    answer:
      "Dr. Jaya Mariam Samuel holds BDS, MDS, and MICOI (Member of the International Congress of Oral Implantologists) credentials. Having visited and observed dental clinics across the USA, South America, Europe, Australia, and Singapore, she maintains ISO 9001:2015 certified quality standards in Pala.",
  },
  {
    id: "faq-kids-seniors",
    question:
      "Do you treat children and elderly patients with dental anxiety or mobility needs?",
    answer:
      "Yes. Our Pedodontics service offers gentle, fear-free dental care and fluoride treatments for children, while elderly patients benefit from wheelchair accessibility, comfortable prosthodontics/dentures, and monitored general anesthesia options when medically indicated.",
  },
  {
    id: "faq-booking",
    question: "How can I book an appointment or ask a question before visiting?",
    answer:
      "You can request your preferred date and time slot directly using the Book Appointment form on this website, call us at +91 8078353535, or send a WhatsApp message for quick consultation and pre-visit guidance.",
  },
];

export const APPOINTMENT_SLOTS = [
  "09:30 AM – 11:00 AM",
  "11:00 AM – 01:00 PM",
  "02:00 PM – 04:00 PM",
  "04:00 PM – 06:00 PM",
] as const;

export const SERVICE_DROPDOWN_OPTIONS = [
  ...TREATMENTS.map((t) => t.name),
  "General Consultation & Checkup",
  "NRI Fast-Track Dental Plan",
];
