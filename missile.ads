with Vec3;

package Missile is

   Max_Init_Range : constant Vec3.F := 5000.0;

   type Missile_Type is (Ballistic, Cruise, Hypersonic);

   type State is record
      Pos : Vec3.Vec3;
      Vel : Vec3.Vec3;
      Kind : Missile_Type;
   end record;

   procedure Init(S : out State);
   procedure Update(S : in out State; Dt : Vec3.F; Step : Integer);

end Missile;
