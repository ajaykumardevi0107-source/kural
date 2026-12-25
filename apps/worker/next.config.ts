import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  transpilePackages: ["@kural/config", "@kural/types", "@kural/ui"],
};

export default nextConfig;
