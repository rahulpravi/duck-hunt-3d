import {
  CLINIC_INFO,
  DOCTOR_PROFILE,
  FAQS,
  TREATMENTS,
} from "@/data/clinic";

export function getClinicJsonLd() {
  const clinicEntity = {
    "@type": ["Dentist", "MedicalClinic"],
    "@id": `${CLINIC_INFO.canonicalUrl}/#clinic`,
    name: CLINIC_INFO.brandFull,
    alternateName: CLINIC_INFO.brandShort,
    description:
      "ISO 9001:2015 certified super speciality dental clinic in Pala, Kottayam led by Dr. Jaya Mariam Samuel (BDS, MDS, MICOI). Offering pain-free root canals, dental implants, clear aligners, kids dentistry, and NRI fast-track dental care.",
    url: `${CLINIC_INFO.canonicalUrl}/`,
    telephone: "+91-8078353535",
    email: CLINIC_INFO.email,
    image: `${CLINIC_INFO.canonicalUrl}/images/hero-clinic.webp`,
    logo: `${CLINIC_INFO.canonicalUrl}/og-image.png`,
    priceRange: "$$",
    currenciesAccepted: "INR",
    isAcceptingNewPatients: true,
    hasMap: CLINIC_INFO.mapsSearchUrl,
    address: {
      "@type": "PostalAddress",
      streetAddress: `${CLINIC_INFO.address.building}, ${CLINIC_INFO.address.locality}`,
      addressLocality: CLINIC_INFO.address.city,
      addressRegion: CLINIC_INFO.address.state,
      postalCode: CLINIC_INFO.address.postalCode,
      addressCountry: CLINIC_INFO.address.countryCode,
    },
    geo: {
      "@type": "GeoCoordinates",
      latitude: CLINIC_INFO.geo.latitude,
      longitude: CLINIC_INFO.geo.longitude,
    },
    areaServed: [
      { "@type": "City", name: "Pala" },
      { "@type": "AdministrativeArea", name: "Kottayam District" },
      { "@type": "State", name: "Kerala" },
    ],
    openingHoursSpecification: [
      {
        "@type": "OpeningHoursSpecification",
        dayOfWeek: [
          "Monday",
          "Tuesday",
          "Wednesday",
          "Thursday",
          "Friday",
          "Saturday",
        ],
        opens: "09:30",
        closes: "18:00",
      },
    ],
    amenityFeature: [
      {
        "@type": "LocationFeatureSpecification",
        name: "Ample On-Site Parking",
        value: true,
      },
      {
        "@type": "LocationFeatureSpecification",
        name: "Air-Conditioned Waiting Area",
        value: true,
      },
      {
        "@type": "LocationFeatureSpecification",
        name: "Wheelchair Accessibility",
        value: true,
      },
    ],
    founder: {
      "@type": "Physician",
      "@id": `${CLINIC_INFO.canonicalUrl}/#doctor`,
      name: DOCTOR_PROFILE.name,
      honorificSuffix: DOCTOR_PROFILE.credentials,
      jobTitle: DOCTOR_PROFILE.role,
      description: DOCTOR_PROFILE.summary,
      medicalSpecialty: "Dentistry",
      worksFor: {
        "@id": `${CLINIC_INFO.canonicalUrl}/#clinic`,
      },
    },
    medicalSpecialty: [
      "Dentistry",
      "Implantology",
      "Endodontics",
      "Orthodontics",
      "Prosthodontics",
      "Periodontics",
      "PediatricDentistry",
      "OralAndMaxillofacialSurgery",
      "CosmeticDentistry",
    ],
    availableService: TREATMENTS.map((treatment) => ({
      "@type": "MedicalProcedure",
      name: treatment.name,
      description: treatment.description,
      procedureType: treatment.categoryLabel,
    })),
  };

  const faqEntity = {
    "@type": "FAQPage",
    "@id": `${CLINIC_INFO.canonicalUrl}/#faq`,
    mainEntity: FAQS.map((item) => ({
      "@type": "Question",
      name: item.question,
      acceptedAnswer: {
        "@type": "Answer",
        text: item.answer,
      },
    })),
  };

  return {
    "@context": "https://schema.org",
    "@graph": [clinicEntity, faqEntity],
  };
}
