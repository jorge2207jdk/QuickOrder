import { UnauthorizedException } from "@nestjs/common";
import type { ExecutionContext } from "@nestjs/common";
import { AuthGuard } from "./auth.guard.js";
import { SupabaseService } from "../supabase/supabase.service.js";
import { beforeEach, describe, expect, it, vi } from "vitest";

describe("AuthGuard", () => {
  const verifiedUser = {
    id: "user-123",
    email: "user@example.com",
  };

  let supabaseService: { verifyAccessToken: ReturnType<typeof vi.fn> };
  let guard: AuthGuard;

  const createContext = (authorization?: string) => {
    const request: any = {
      headers: authorization ? { authorization } : {},
    };

    const context = {
      switchToHttp: () => ({
        getRequest: () => request,
      }),
    } as unknown as ExecutionContext;

    return { context, request };
  };

  beforeEach(() => {
    supabaseService = {
      verifyAccessToken: vi.fn(),
    };
    guard = new AuthGuard(supabaseService as unknown as SupabaseService);
  });

  it("rejects a request without an Authorization header", async () => {
    const { context } = createContext();

    await expect(guard.canActivate(context)).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
    expect(supabaseService.verifyAccessToken).not.toHaveBeenCalled();
  });

  it("rejects a request with an empty Bearer token", async () => {
    const { context } = createContext("Bearer   ");

    await expect(guard.canActivate(context)).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
    expect(supabaseService.verifyAccessToken).not.toHaveBeenCalled();
  });

  it("rejects a request with a token Supabase does not verify", async () => {
    const { context } = createContext("Bearer invalid-token");
    supabaseService.verifyAccessToken.mockRejectedValue(
      new UnauthorizedException("Invalid or expired access token"),
    );

    await expect(guard.canActivate(context)).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it("attaches the verified user and token to the request", async () => {
    const { context, request } = createContext("Bearer valid-token");
    supabaseService.verifyAccessToken.mockResolvedValue(verifiedUser as any);

    await expect(guard.canActivate(context)).resolves.toBe(true);

    expect(supabaseService.verifyAccessToken).toHaveBeenCalledWith(
      "valid-token",
    );
    expect(request.user).toEqual({
      id: "user-123",
      email: "user@example.com",
    });
    expect(request.accessToken).toBe("valid-token");
  });

  it("uses null when the verified user has no email", async () => {
    const { context, request } = createContext("Bearer valid-token");
    supabaseService.verifyAccessToken.mockResolvedValue({
      id: "user-456",
    } as any);

    await guard.canActivate(context);

    expect(request.user).toEqual({
      id: "user-456",
      email: null,
    });
  });
});
