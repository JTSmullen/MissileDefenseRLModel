with Vec3;
with Interceptor;
with Missile;

package APN is

   -- Calculates the acceleration command (Cmd) for the Interceptor
   -- to hit the Missile using Proportional Navigation.
   procedure Compute(I : in Interceptor.State; 
                     M : in Missile.State; 
                     Cmd : out Vec3.Vec3);

end APN;