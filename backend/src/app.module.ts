import { Module } from "@nestjs/common";
import { AuthModule } from "./auth/auth.module.js";
import { SupabaseModule } from "./supabase/supabase.module.js";

@Module({
  imports: [SupabaseModule, AuthModule],
  controllers: [],
  providers: [],
})
export class AppModule {}
