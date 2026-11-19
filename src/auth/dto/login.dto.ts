import { IsEmail, IsString, MinLength } from 'class-validator';

export class LoginDto {
    userid: number;

    @MinLength(4)
    username: string;

    @IsString()
    @MinLength(8)
    password: string;
}