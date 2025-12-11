-- missile.ads
-- package to define an incoming missile and its current state

with Vec3;

package Missile is

   -- max range of the missile
   Max_Init_Range : constant Vec3.F := 5000.0;

   -- the type of missile
   type Missile_Type is (Ballistic, Cruise, Hypersonic);

   -- its current position vector, velocity vector, and type
   type State is record
      Pos : Vec3.Vec3;
      Vel : Vec3.Vec3;
      Kind : Missile_Type;
   end record;

   -- initialize the missile's state
   procedure Init(S : out State);
   
   -- updates the missiles state in the physics sim
   procedure Update(S : in out State; Dt : Vec3.F; Step : Integer);

end Missile;
