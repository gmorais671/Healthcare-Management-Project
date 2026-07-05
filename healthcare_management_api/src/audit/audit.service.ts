import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma.service';

@Injectable()
export class AuditService {
  constructor(private prisma: PrismaService) {}

  async log(
    changedBy: number | string | bigint | null,
    action: string,
    entityName: string,
    entityId: number | string | bigint | null,
    newData?: any,
    tx?: any,
  ) {
    const client = tx ?? this.prisma;

    return client.audit_log.create({
      data: {
        changed_by: changedBy != null ? BigInt(String(changedBy)) : null,
        action,
        entity_name: entityName,
        entity_id: entityId != null ? BigInt(String(entityId)) : null,
        new_data: newData ?? null,
      },
    });
  }
}
