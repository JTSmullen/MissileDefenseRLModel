with Vec3; use Vec3;

package body APN is

   -- Proportional Navigation Constant
   -- 3.0 is standard, 4.0-5.0 is better for high-speed intercepts.
   N_Const : constant F := 5.0; 

   procedure Compute(I : Interceptor.State; M : Missile.State; Cmd : out Vec3.Vec3) is
      R_Vec   : Vec3.Vec3; -- Relative Position
      V_Rel   : Vec3.Vec3; -- Relative Velocity
      Omega   : Vec3.Vec3; -- Line of Sight Rotation Rate
      R_Mag   : F;
      Vc      : F;         -- Closing Velocity
   begin
      -- 1. Relative Kinematics
      R_Vec := Sub(M.Pos, I.Pos); -- Vector from Interceptor to Target
      V_Rel := Sub(M.Vel, I.Vel); -- Relative Velocity
      
      R_Mag := Norm(R_Vec);

      -- Safety check to avoid divide by zero at impact
      if R_Mag < 1.0 then
         Cmd := (0.0, 0.0, 0.0);
         return;
      end if;

      -- 2. Calculate LOS Rotation Rate (Omega)
      -- Omega = (R x V_rel) / (R . R)
      Omega := Scale(Cross(R_Vec, V_Rel), 1.0 / (R_Mag * R_Mag));

      -- 3. Calculate Effective Closing Velocity
      -- Ideally Vc = -Rate_Of_Change_Of_Range, but |V_rel| is a safe approx for pure PN
      Vc := Norm(V_Rel);

      -- 4. Calculate Acceleration Command
      -- Accel = N * Vc * (Omega x Unit(V_Interceptor))
      -- NOTE: We use Unit(I.Vel) to ensure command is perpendicular to flight path
      
      if Norm(I.Vel) > 1.0 then
         Cmd := Scale(Cross(Omega, I.Vel), N_Const); 
         -- Using I.Vel instead of Unit(I.Vel) * Vc scales it correctly for True Pro-Nav
      else
         -- If we aren't moving yet, just guide towards the target directly
         Cmd := Scale(Unit(R_Vec), 100.0);
      end if;

   end Compute;

end APN;