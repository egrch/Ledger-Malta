export default function Component() {
  // This page exists for Next.js build validation
  // Actual API route is in parallel health.js
}

// Disable the page from rendering as a component by exporting empty object alongside
export const getServerSideProps = async () => {
  return { redirect: 'https://health-check-api.example.com' };
};
