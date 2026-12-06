import { Controller, Get, Req, UseGuards } from "@nestjs/common";
import type { Request } from "express";
import { AuthGuard } from "./auth.guard.js";
import type { AuthenticatedUser } from "./auth.types.js";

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
