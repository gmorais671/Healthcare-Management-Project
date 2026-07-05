import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';
import { CreateConsultationDto } from './dto/create-consultation.dto';

@Injectable()
export class ConsultationsService {
  constructor(private prisma: PrismaService) {}

  async create(data: CreateConsultationDto, doctorIdParam: string | number | bigint) {
    const patientId = BigInt(data.patient_id);
    const doctorId = BigInt(String(doctorIdParam));

    const patient = await this.prisma.patients.findUnique({
      where: { id: patientId },
      include: { patient_background: true },
    });

    if (!patient) {
      throw new NotFoundException('Paciente não encontrado');
    }

    return this.prisma.$transaction(async (tx) => {
      const consultation = await tx.consultations.create({
        data: {
          patient_id: patientId,
          doctor_id: doctorId,
          hma: data.hma,
          conduct: data.conduct,
        },
      });

      if (patient.patient_background && patient.patient_background.length > 0) {
        const snapshots = patient.patient_background.map((bg) => ({
          consultation_id: consultation.id,
          type: bg.type,
          description: bg.description,
        }));

        await tx.consultation_snapshot.createMany({
          data: snapshots,
        });
      }

      await tx.audit_log.create({
        data: {
          changed_by: doctorId,
          action: 'create_consultation',
          entity_name: 'consultations',
          entity_id: consultation.id,
          new_data: {
            patient_id: patientId.toString(),
            hma: data.hma,
            snapshot_count: patient.patient_background?.length ?? 0,
          },
        },
      });

      return consultation;
    });
  }
}
