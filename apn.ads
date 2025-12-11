-- apn.ads
-- package to compute the acceleration command for the interceptor

-- apn or augemented proportional navigation is an algorithm that is used in many
-- missile guidance systems to guide the inteceptor to the target.

with Vec3;
with Interceptor;
with Missile;

package APN is

   -- compute the apn command vector
   procedure Compute(I : in Interceptor.State; 
                     M : in Missile.State; 
                     Cmd : out Vec3.Vec3);

end APN;