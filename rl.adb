with Ada.Numerics.Float_Random; use Ada.Numerics.Float_Random;
with Ada.Numerics.Elementary_Functions; use Ada.Numerics.Elementary_Functions;
with Missile; use Missile;
with Vec3; use Vec3;
with Classifier;

package body RL is
   
   Gen : Generator;

   type QRow is array (0 .. 2) of Vec3.F;
   type QTable is array (0 .. 2, 0 .. Range_Bins - 1) of QRow;
   Q : QTable;

   Alpha : constant Vec3.F := 0.6;
   Gamma : constant Vec3.F := 0.95;
   Epsilon_Init : constant Vec3.F := 1.0;
   Epsilon_Min  : constant Vec3.F := 0.02;

   procedure Init is
   begin
      Reset(Gen);
      for i in Q'Range(1) loop
         for j in Q'Range(2) loop
            for a in Q(i,j)'Range loop
               Q(i,j)(a) := 0.0;
            end loop;
         end loop;
      end loop;
   end Init;

   function Range_To_Bin(r : Vec3.F) return Integer is
      Safe_R : Vec3.F := r;
      b : Integer;
   begin
      if Safe_R < 0.0 then Safe_R := 0.0; end if;
      if Safe_R > Max_Range then Safe_R := Max_Range; end if;

      b := Integer(Vec3.F(Range_Bins) * (Safe_R / Max_Range));

      if b < 0 then return 0;
      elsif b >= Range_Bins then return Range_Bins - 1;
      else return b;
      end if;
   end Range_To_Bin;

   function Clamp_Class(C : Integer) return Integer is
   begin
      if C < 0 then return 0;
      elsif C > 2 then return 2;
      else return C;
      end if;
   end Clamp_Class;

   procedure Select_Action(Pred_Class : Integer; Target_Range : Vec3.F; Eps : Vec3.F; Action : out Integer) is
      p : Vec3.F := Vec3.F(Random(Gen));
      rbin : Integer := Range_To_Bin(Target_Range);
      Safe_Class : Integer := Clamp_Class(Pred_Class);
      best_idx : Integer := 0;
      best_q   : Vec3.F;
   begin
      best_q := Q(Safe_Class, rbin)(0);

      if p < Eps then
         Action := Integer(Float'Floor(3.0 * Random(Gen)));
         if Action > 2 then Action := 2; end if;
         return;
      else
         for i in 0 .. 2 loop
            if Q(Safe_Class, rbin)(i) > best_q then
               best_q := Q(Safe_Class, rbin)(i);
               best_idx := i;
            end if;
         end loop;
         Action := best_idx;
      end if;
   end Select_Action;

   procedure Update_Q(Pred_Class : Integer; Target_Range : Vec3.F; Action : Integer; Reward : Vec3.F) is
      rbin : Integer := Range_To_Bin(Target_Range);
      Safe_Class : Integer := Clamp_Class(Pred_Class);
      oldq : Vec3.F := Q(Safe_Class, rbin)(Action);
   begin
      Q(Safe_Class, rbin)(Action) := oldq + Alpha * (Reward + Gamma * 0.0 - oldq);
   end Update_Q;

   procedure Best_Action(Pred_Class : Integer; Target_Range : Vec3.F; Action : out Integer) is
      rbin : Integer := Range_To_Bin(Target_Range);
      Safe_Class : Integer := Clamp_Class(Pred_Class);
      best_idx : Integer := 0;
      best_q : Vec3.F := Q(Safe_Class, rbin)(0);
   begin
      for i in 0 .. 2 loop
         if Q(Safe_Class, rbin)(i) > best_q then
            best_q := Q(Safe_Class, rbin)(i);
            best_idx := i;
         end if;
      end loop;
      Action := best_idx;
   end Best_Action;
end RL;