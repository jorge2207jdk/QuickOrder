import { Module } from "@nestjs/common";
import { SupabaseModule } from "../supabase/supabase.module.js";
import { AuthController } from "./auth.controller.js";
import { AuthGuard } from "./auth.guard.js";

@Module({
  imports: [SupabaseModule],
  controllers: [AuthController],
  providers: [AuthGuard],
  exports: [AuthGuard],
})
export class AuthModule {}
