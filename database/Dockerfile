# Database image: PostgreSQL with schema + seed data auto-loaded on first start
FROM postgres:16-alpine
ENV POSTGRES_DB=elite_exam_prep
ENV POSTGRES_USER=elite_user
ENV POSTGRES_PASSWORD=elite_pass
COPY init.sql /docker-entrypoint-initdb.d/init.sql
EXPOSE 5432
HEALTHCHECK --interval=10s --timeout=3s CMD pg_isready -U elite_user -d elite_exam_prep || exit 1
