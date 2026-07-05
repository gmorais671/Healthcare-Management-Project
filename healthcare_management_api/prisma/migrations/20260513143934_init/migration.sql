-- CreateTable
CREATE TABLE "audit_log" (
    "id" BIGSERIAL NOT NULL,
    "entity_name" VARCHAR(100) NOT NULL,
    "entity_id" BIGINT NOT NULL,
    "action" VARCHAR(20) NOT NULL,
    "changed_by" BIGINT,
    "changed_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "new_data" JSONB,

    CONSTRAINT "audit_log_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "consultation_snapshot" (
    "id" BIGSERIAL NOT NULL,
    "consultation_id" BIGINT NOT NULL,
    "type" VARCHAR(20) NOT NULL,
    "description" TEXT NOT NULL,

    CONSTRAINT "consultation_snapshot_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "consultations" (
    "id" BIGSERIAL NOT NULL,
    "patient_id" BIGINT NOT NULL,
    "doctor_id" BIGINT NOT NULL,
    "hma" TEXT,
    "conduct" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "consultations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "patient_background" (
    "id" BIGSERIAL NOT NULL,
    "patient_id" BIGINT,
    "type" VARCHAR(20) NOT NULL,
    "description" TEXT NOT NULL,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "patient_background_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "patients" (
    "id" BIGSERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "birth_date" DATE NOT NULL,
    "gender" CHAR(1),
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "patients_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "users" (
    "id" BIGSERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "email" VARCHAR(120) NOT NULL,
    "password_hash" TEXT NOT NULL,
    "role" VARCHAR(30) NOT NULL DEFAULT 'doctor',
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

CREATE OR REPLACE VIEW v_patient_overview AS
SELECT
  p.id,
  p.name,
  p.birth_date,
  date_part('year', age(p.birth_date))::int AS age,
  p.gender,
  p.created_at AS patient_created_at,

  c_last.id AS last_consultation_id,
  c_last.created_at AS last_consultation_at,
  c_last.hma AS last_hma,
  c_last.conduct AS last_conduct,
  c_last.doctor_id AS last_doctor_id,

  u.name AS last_doctor_name,

  COALESCE(c_stats.consultations_count, 0) AS consultations_count,

  COALESCE(pb.latest_backgrounds, '') AS latest_backgrounds

FROM patients p

LEFT JOIN LATERAL (
  SELECT c2.*
  FROM consultations c2
  WHERE c2.patient_id = p.id
  ORDER BY c2.created_at DESC
  LIMIT 1
) c_last ON true

LEFT JOIN users u ON u.id = c_last.doctor_id

LEFT JOIN (
  SELECT patient_id, COUNT(*) AS consultations_count
  FROM consultations
  GROUP BY patient_id
) c_stats ON c_stats.patient_id = p.id

LEFT JOIN LATERAL (
  SELECT string_agg(pb2.type || ': ' || left(pb2.description, 200), '; ' ORDER BY pb2.created_at DESC) AS latest_backgrounds
  FROM patient_background pb2
  WHERE pb2.patient_id = p.id
) pb ON true
;

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- AddForeignKey
ALTER TABLE "audit_log" ADD CONSTRAINT "audit_log_changed_by_fkey" FOREIGN KEY ("changed_by") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "consultation_snapshot" ADD CONSTRAINT "consultation_snapshot_consultation_id_fkey" FOREIGN KEY ("consultation_id") REFERENCES "consultations"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "consultations" ADD CONSTRAINT "consultations_doctor_id_fkey" FOREIGN KEY ("doctor_id") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "consultations" ADD CONSTRAINT "consultations_patient_id_fkey" FOREIGN KEY ("patient_id") REFERENCES "patients"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "patient_background" ADD CONSTRAINT "patient_background_patient_id_fkey" FOREIGN KEY ("patient_id") REFERENCES "patients"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- CreateTable
CREATE TABLE "patient_users" (
    "patient_id" BIGINT NOT NULL,
    "user_id" BIGINT NOT NULL,
    "assigned_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "patient_users_pkey" PRIMARY KEY ("patient_id", "user_id")
);

-- AddForeignKey
ALTER TABLE "patient_users" ADD CONSTRAINT "patient_users_patient_id_fkey" FOREIGN KEY ("patient_id") REFERENCES "patients"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "patient_users" ADD CONSTRAINT "patient_users_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;
