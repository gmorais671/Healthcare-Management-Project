import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';
import { CreatePatientDto } from './dto/create-patient.dto';

@Injectable()
export class PatientsService {
  constructor(private prisma: PrismaService) {}

  async findAll(userId?: string, role?: string) {
    if (role === 'admin') {
      return this.findAllPatients();
    }

    const userIdBigInt = this.parseUserId(userId);
    const patientIds = await this.getPatientIdsByUserId(userIdBigInt);

    if (patientIds.length === 0) {
      return [];
    }

    return this.findPatientsByIds(patientIds);
  }

  async findOne(id: string, userId?: string, role?: string) {
    const patientId = this.parsePatientId(id);

    await this.assertPatientAccess(patientId, userId, role);

    return this.getPatientDetails(patientId, id);
  }

  async create(data: CreatePatientDto, userId?: string) {
    const userIdBigInt = this.parseUserId(userId);

    return this.prisma.$transaction(async (tx) => {
      const patient = await tx.patients.create({
        data: {
          name: data.name,
          birth_date: new Date(data.birth_date),
          gender: data.gender,
        },
      });

      const txAny = tx as any;
      if (txAny.patient_users && typeof txAny.patient_users.create === 'function') {
        await txAny.patient_users.create({
          data: {
            patient_id: patient.id,
            user_id: userIdBigInt,
          },
        });
      } else {
        await tx.$executeRaw`
          INSERT INTO patient_users (patient_id, user_id, assigned_at)
          VALUES (${patient.id}, ${userIdBigInt}, now())
        `;
      }

      return patient;
    });
  }

  async updateBackgrounds(
    patientId: string,
    backgrounds: { type: string; description: string }[],
    userId?: string,
    role?: string,
  ) {
    const id = this.parsePatientId(patientId);

    await this.assertPatientExists(id, patientId);
    await this.assertPatientAccess(id, userId, role);

    return this.updatePatientBackgrounds(id, backgrounds);
  }

  async getOverview() {
    return this.prisma.$queryRaw`SELECT * FROM v_patient_overview`;
  }

  private async findAllPatients() {
    return this.prisma.patients.findMany({
      select: {
        id: true,
        name: true,
        birth_date: true,
        consultations: {
          orderBy: { created_at: 'desc' },
          take: 1,
        },
      },
    });
  }

  private async findPatientsByIds(patientIds: bigint[]) {
    return this.prisma.patients.findMany({
      where: {
        id: {
          in: patientIds,
        },
      },
      select: {
        id: true,
        name: true,
        birth_date: true,
        consultations: {
          orderBy: { created_at: 'desc' },
          take: 1,
        },
      },
    });
  }

  private async getPatientDetails(patientId: bigint, originalId: string) {
    const [patient, consultations] = await Promise.all([
      this.prisma.patients.findUnique({
        where: { id: patientId },
        include: {
          patient_background: true,
        },
      }),
      this.prisma.consultations.findMany({
        where: { patient_id: patientId },
        orderBy: { created_at: 'desc' },
        take: 5,
        include: {
          consultation_snapshots: true,
        },
      }),
    ]);

    if (!patient) {
      throw new NotFoundException(`Patient with id ${originalId} not found`);
    }

    return {
      ...patient,
      consultations,
    };
  }

  private async updatePatientBackgrounds(
    patientId: bigint,
    backgrounds: { type: string; description: string }[],
  ) {
    return this.prisma.$transaction(async (tx) => {
      await tx.patient_background.deleteMany({
        where: { patient_id: patientId },
      });

      if (backgrounds && backgrounds.length > 0) {
        await tx.patient_background.createMany({
          data: backgrounds.map((bg) => ({
            patient_id: patientId,
            type: bg.type,
            description: bg.description,
          })),
        });
      }

      return tx.patients.findUnique({
        where: { id: patientId },
        include: { patient_background: true },
      });
    });
  }

  private async assertPatientExists(patientId: bigint, originalId: string) {
    const patient = await this.prisma.patients.findUnique({
      where: { id: patientId },
    });

    if (!patient) {
      throw new NotFoundException(`Patient with id ${originalId} not found`);
    }
  }

  private async assertPatientAccess(patientId: bigint, userId?: string, role?: string) {
    if (role === 'admin') {
      return;
    }

    if (!userId) {
      throw new ForbiddenException('User id is required');
    }

    const userIdBigInt = this.parseUserId(userId);
    const assigned = await this.isPatientAssignedToUser(patientId, userIdBigInt);

    if (!assigned) {
      throw new NotFoundException(`Patient with id ${patientId.toString()} not found`);
    }
  }

  private async isPatientAssignedToUser(patientId: bigint, userId: bigint) {
    const result = await this.prisma.$queryRaw<Array<{ exists: boolean }>>`
      SELECT EXISTS (
        SELECT 1
        FROM patient_users
        WHERE patient_id = ${patientId}
          AND user_id = ${userId}
      ) AS "exists"
    `;

    return result[0]?.exists ?? false;
  }

  private async getPatientIdsByUserId(userId: bigint) {
    const rows = await this.prisma.$queryRaw<Array<{ patient_id: bigint }>>`
      SELECT patient_id
      FROM patient_users
      WHERE user_id = ${userId}
      ORDER BY assigned_at DESC
    `;

    return rows.map((row) => row.patient_id);
  }

  private parsePatientId(id: string): bigint {
    try {
      return BigInt(id);
    } catch {
      throw new NotFoundException(`Patient with id ${id} not found`);
    }
  }

  private parseUserId(id?: string): bigint {
    if (!id) {
      throw new ForbiddenException('User id is required');
    }

    try {
      return BigInt(id);
    } catch {
      throw new ForbiddenException('Invalid user id');
    }
  }
}
