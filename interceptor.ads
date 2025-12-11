-- interceptor.ads
-- package for managing interceptor states and actions

with Vec3; use Vec3;

package Interceptor is
   -- maps to action 0/1/2
   type Interceptor_Type is (Standard, Fast, Agile);

   -- the current state of an interceptor
   type State is record
      Pos        : Vec3.Vec3;
      Vel        : Vec3.Vec3;
      Kind       : Interceptor_Type;
      Max_Speed  : F;
      Max_G      : F;
      Fuel       : F;
      Time_Alive : F;
   end record;

   -- initialize an interceptor state with a given type
   procedure Init(S : out State; Kind : Interceptor_Type);
   
   -- update the state in the physics sim
   procedure Update(S : in out State; Cmd : Vec3.Vec3; Dt : F);
end Interceptor;