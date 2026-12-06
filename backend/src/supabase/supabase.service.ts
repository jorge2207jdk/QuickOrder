import {
  Injectable,
  ServiceUnavailableException,
  UnauthorizedException,
} from "@nestjs/common";
import { createClient } from "@supabase/supabase-js";
import type { SupabaseClient, User } from "@supabase/supabase-js";

@Injectable()
export class SupabaseService {
  private createClientForRequest(accessToken?: string): SupabaseClient {
    const supabaseUrl = process.env.SUPABASE_URL;
    const supabaseAnonKey = process.env.SUPABASE_ANON_KEY;

    if (!supabaseUrl || !supabaseAnonKey) {
      throw new ServiceUnavailableException(
        "Supabase server configuration is missing",
      );
    }

    return createClient(supabaseUrl, supabaseAnonKey, {
      global: accessToken
        ? {
            headers: {
              Authorization: `Bearer ${accessToken}`,
            },
          }
        : undefined,
      auth: {
        persistSession: false,
        autoRefreshToken: false,
        detectSessionInUrl: false,
      },
    });
  }

  async verifyAccessToken(accessToken: string): Promise<User> {
    const supabase = this.createClientForRequest();
    const { data, error } = await supabase.auth.getUser(accessToken);

    if (error || !data.user) {
      throw new UnauthorizedException("Invalid or expired access token");
    }

    return data.user;
  }

  createUserScopedClient(accessToken: string): SupabaseClient {
    // Create a client for this request only. Never store a user's token
    // in a singleton client shared by concurrent requests.
    return this.createClientForRequest(accessToken);
  }
}
