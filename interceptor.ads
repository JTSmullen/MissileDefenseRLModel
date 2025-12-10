with Vec3; use Vec3;

package Interceptor is
   type Interceptor_Type is (Standard, Fast, Agile); -- Maps to Action 0, 1, 2

   type State is record
      Pos        : Vec3.Vec3;
      Vel        : Vec3.Vec3;
      Kind       : Interceptor_Type;
      Max_Speed  : F;
      Max_G      : F;
      Fuel       : F;
      Time_Alive : F;
   end record;

   procedure Init(S : out State; Kind : Interceptor_Type);
   procedure Update(S : in out State; Cmd : Vec3.Vec3; Dt : F);
end Interceptor;