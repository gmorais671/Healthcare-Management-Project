import { IsArray, IsIn, IsNotEmpty, IsString, ValidateNested } from 'class-validator';
import { Type } from 'class-transformer';

export class BackgroundItemDto {
  @IsIn(['allergy', 'comorbidity', 'muc'])
  type: string;

  @IsString()
  @IsNotEmpty()
  description: string;
}

export class UpdateBackgroundsDto {
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => BackgroundItemDto)
  backgrounds: BackgroundItemDto[];
}
