import * as dotenv from 'dotenv';
dotenv.config();

import { PrismaService } from '../src/prisma.service';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaService();

async function main() {
  const email = process.env.EMAIL_DEFAULT ?? 'admin@healthcare.com';
  const password = process.env.PASSWORD_DEFAULT ?? 'admin123';
  const saltRounds = 10;
  const hash = await bcrypt.hash(password, saltRounds);

  const admin = await prisma.users.upsert({
    where: { email: email },
    update: {},
    create: {
      name: 'Administrador',
      email: email,
      password_hash: hash,
      role: 'admin',
      is_active: true,
    },
  });

  console.log('Usuário Admin criado com sucesso:', admin.email);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
