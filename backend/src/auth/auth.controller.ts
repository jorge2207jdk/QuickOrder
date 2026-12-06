import { Controller, Get, Req, UseGuards } from "@nestjs/common";
import { Request } from "express";
import { AuthGuard } from "./auth.guard";
import { AuthenticatedUser } from "./auth.types";

type AuthenticatedRequest = Request & {
  user: AuthenticatedUser;
};

@Controller("auth")
export class AuthController {
  @Get("me")
  @UseGuards(AuthGuard)
  getCurrentUser(@Req() request: AuthenticatedRequest) {
    return {
      id: request.user.id,
      email: request.user.email,
    };
  }
}
