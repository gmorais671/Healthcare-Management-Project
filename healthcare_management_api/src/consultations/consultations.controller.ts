import { Controller, Post, Body, UseGuards, Req } from '@nestjs/common';
import { ConsultationsService } from './consultations.service';
import { CreateConsultationDto } from './dto/create-consultation.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';

@UseGuards(JwtAuthGuard)
@Controller('consultations')
export class ConsultationsController {
  constructor(private readonly consultationsService: ConsultationsService) {}

  @Post()
  create(@Req() req: any, @Body() createConsultationDto: CreateConsultationDto) {
    const doctorId = req.user?.userId; 
    return this.consultationsService.create(createConsultationDto, doctorId);
  }
}
