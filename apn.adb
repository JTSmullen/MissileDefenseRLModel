with Vec3; use Vec3;

package body APN is

   -- the constant in the equation, anywhere from 3.0 - 5.0 is normal
   N_Const : constant F := 5.0; 

   -- Compute the APN command vector
   procedure Compute(I : Interceptor.State; M : Missile.State; Cmd : out Vec3.Vec3) is
      R_Vec   : Vec3.Vec3; -- Relative Position
      V_Rel   : Vec3.Vec3; -- Relative Velocity
      Omega   : Vec3.Vec3; -- Line of Sight Rotation Rate
      R_Mag   : F;
      Vc      : F;         -- Closing Velocity
   begin
      -- find the relatives
      R_Vec := Sub(M.Pos, I.Pos);
      V_Rel := Sub(M.Vel, I.Vel);
      
      R_Mag := Norm(R_Vec);

      -- dont hit a divide by zero error
      if R_Mag < 1.0 then
         Cmd := (0.0, 0.0, 0.0);
         return;
      end if;

      -- find the los rotation rate vector
      -- scale the cross product of the relatives divided by the magnitude squared
      Omega := Scale(Cross(R_Vec, V_Rel), 1.0 / (R_Mag * R_Mag));

      -- find the closing velocity between the two
      Vc := Norm(V_Rel);

      -- calculate the command vector
      if Norm(I.Vel) > 1.0 then
         -- Using I.Vel instead of Unit(I.Vel) * Vc scales it correctly
         Cmd := Scale(Cross(Omega, I.Vel), N_Const); 
      else
         -- if not moving then point at the target
         Cmd := Scale(Unit(R_Vec), 100.0);
      end if;

   end Compute;

end APN;