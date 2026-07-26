FROM node:22-alpine

# PNPM সক্রিয় করা
RUN corepack enable && corepack prepare pnpm@10 --activate

WORKDIR /app

# ১. রুট কনফিগারেশন কপি
COPY package.json pnpm-workspace.yaml pnpm-lock.yaml* ./

ARG SERVICE_PATH

# ২. সার্ভিসের package.json এবং .env কপি (পোস্ট-ইন্সটল এরর এড়াতে)
COPY ${SERVICE_PATH}/package.json ./${SERVICE_PATH}/
COPY ${SERVICE_PATH}/.env* ./${SERVICE_PATH}/

# ৩. Prisma সংক্রান্ত ফাইল কপি
COPY ${SERVICE_PATH}/prisma* ./${SERVICE_PATH}/prisma/
COPY ${SERVICE_PATH}/prisma.config.* ./${SERVICE_PATH}/

# ৪. PNPM-কে Prisma Build Scripts রান করার অনুমতি দেওয়া
ENV PNPM_ONLY_BUILT_DEPENDENCIES=prisma,@prisma/engines

# ৫. প্যাকেজ ইন্সটল
RUN pnpm install --filter ./${SERVICE_PATH}... --prod=false

# ৬. পুরো সার্ভিসের সোর্স কোড কপি
COPY ${SERVICE_PATH} ./${SERVICE_PATH}

WORKDIR /app/${SERVICE_PATH}

# ৭. Prisma Client জেনারেট
RUN if [ -e "./prisma/schema.prisma" ] || [ -d "./prisma/schema" ] || [ -f "./prisma.config.ts" ]; then \
        pnpm exec prisma generate; \
    fi

# ৮. TypeScript বিল্ড (টাইপ চেকিংয়ের জন্য)
RUN pnpm build

# ৯. ডেভেলপমেন্ট হট-রিলোডের জন্য স্টার্ট কমান্ড
CMD ["pnpm", "dev"]