with Ada.Numerics.Float_Random; use Ada.Numerics.Float_Random;
with Ada.Numerics.Elementary_Functions; use Ada.Numerics.Elementary_Functions;
with Vec3; use Vec3;

package body Missile is

   Gen : Generator;

   function RF(L, H : F) return F is
   begin
      return F(Float(L) + (Float(H) - Float(L)) * Random(Gen));
   end RF;

   procedure Init(S : out State) is
      R : F := RF(0.0, 1.0);
      Speed : F;
      Dir : Vec3.Vec3; 
   begin
      if R < 0.33 then
         S.Kind := Ballistic;
         Speed := RF(280.0, 380.0); -- Fast descent
      elsif R < 0.66 then
         S.Kind := Cruise;
         Speed := RF(180.0, 250.0); -- Slower
      else
         S.Kind := Hypersonic;
         Speed := RF(350.0, 550.0); -- Fast
      end if;

      Dir := Unit((X => RF(-1.0, 1.0), Y => RF(-1.0, 1.0), Z => RF(0.1, 0.8)));
      S.Pos := Scale(Dir, Max_Init_Range);
      S.Vel := Scale(Unit(Scale(S.Pos, -1.0)), Speed);
   end Init;

   procedure Update(S : in out State; Dt : F; Step : Integer) is
      Lat : Vec3.Vec3 := (X => 0.0, Y => 0.0, Z => 0.0);
   begin
      case S.Kind is
         when Hypersonic =>
            -- REDUCED WOBBLE: Was 100/80. Now 50/40.
            -- Physically possible to hit now.
            Lat := ( X => F(50.0 * Sin(Float(Step) * 0.1)),
                     Y => F(40.0 * Cos(Float(Step) * 0.08)),
                     Z => F(20.0 * Sin(Float(Step) * 0.05)) );
         when Ballistic =>
            Lat := (X => 0.0, Y => 0.0, Z => -9.81);
         when Cruise =>
            Lat := (X => 0.0, Y => 0.0, Z => 0.0);
      end case;

      S.Vel := Add(S.Vel, Scale(Lat, Dt));
      S.Pos := Add(S.Pos, Scale(S.Vel, Dt));
   end Update;

begin
   Reset(Gen);
end Missile;