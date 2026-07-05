import { Controller, Get, Post, Put, Body, Param, UseGuards, Req } from '@nestjs/common';
import { PatientsService } from './patients.service';
import { CreatePatientDto } from './dto/create-patient.dto';
import { convertBigInt } from '../utils/convert-bigint';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { UpdateBackgroundsDto } from './dto/update-backgrounds.dto';

@UseGuards(JwtAuthGuard)
@Controller('patients')
export class PatientsController {
  constructor(private readonly patientsService: PatientsService) {}

  private extractUserIdFromReq(req: any): string | undefined {
    return (
      req.user?.userId ??
      req.user?.user_id ??
      req.user?.id ??
      req.user?.sub ??
      req.user?.uid
    )?.toString();
  }

  @Get('overview')
  async getOverview(){
    const overview = await this.patientsService.getOverview();
    return convertBigInt(overview);
  }
  
  @Get()
  async findAll(@Req() req: any) {
    const userId = this.extractUserIdFromReq(req);
    const role = req.user?.role;

    const result = await this.patientsService.findAll(userId, role);
    return convertBigInt(result);
  }

  @Get(':id')
  async findOne(@Param('id') id: string, @Req() req: any) {
    const userId = this.extractUserIdFromReq(req);
    const role = req.user?.role;

    const result = await this.patientsService.findOne(id, userId, role);
    return convertBigInt(result);
  }

  @Put(':id/backgrounds')
  async updateBackgrounds(
    @Param('id') id: string,
    @Body() dto: UpdateBackgroundsDto,
    @Req() req: any,
  ) {
    const userId = this.extractUserIdFromReq(req);
    const role = req.user?.role;

    const result = await this.patientsService.updateBackgrounds(id, dto.backgrounds, userId, role);
    return convertBigInt(result);
  }

  @Post()
  async create(@Body() createPatientDto: CreatePatientDto, @Req() req: any) {
    const userId = this.extractUserIdFromReq(req);
    const created = await this.patientsService.create(createPatientDto, userId);
    return convertBigInt(created);
  }
}
