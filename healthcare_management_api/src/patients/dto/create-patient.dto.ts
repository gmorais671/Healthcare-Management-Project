import { IsString, IsNotEmpty, IsDateString, IsOptional, IsIn } from 'class-validator';

export class CreatePatientDto {
  @IsString()
  @IsNotEmpty({ message: 'O nome é obrigatório' })
  name: string;

  @IsDateString({}, { message: 'Data de nascimento inválida' })
  @IsNotEmpty()
  birth_date: string;

  @IsOptional()
  @IsIn(['M', 'F'], { message: 'Gênero deve ser "M" ou "F"' })
  gender?: string;
}
