import {
  Injectable,
  UnauthorizedException,
} from "@nestjs/common";
import type { CanActivate, ExecutionContext } from "@nestjs/common";
import type { Request } from "express";
import { SupabaseService } from "../supabase/supabase.service.js";
import type { AuthenticatedUser } from "./auth.types.js";

type AuthenticatedRequest = Request & {
  user?: AuthenticatedUser;
  accessToken?: string;
};

@Injectable()
export class AuthGuard implements CanActivate {
  constructor(private readonly supabaseService: SupabaseService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const authorization = request.headers.authorization;

    if (!authorization?.startsWith("Bearer ")) {
      throw new UnauthorizedException("Bearer token is required");
    }

    const accessToken = authorization.slice("Bearer ".length).trim();

    if (!accessToken) {
      throw new UnauthorizedException("Bearer token is required");
    }

    const user = await this.supabaseService.verifyAccessToken(accessToken);

    request.user = {
      id: user.id,
      email: user.email ?? null,
    };
    request.accessToken = accessToken;

    return true;
  }
}
