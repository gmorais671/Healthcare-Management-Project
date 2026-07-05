import { IsString, IsNotEmpty, IsNumberString, IsOptional } from 'class-validator';

export class CreateConsultationDto {
  @IsNumberString()
  @IsNotEmpty()
  patient_id: string;

  @IsString()
  @IsOptional()
  hma?: string;

  @IsString()
  @IsOptional()
  conduct?: string;
}
