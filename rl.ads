with Missile; use Missile;
with Classifier;
with Vec3; use Vec3;


package RL is
   Max_Range : constant Vec3.F := Vec3.F(Missile.Max_Init_Range);
   Range_Bins : constant Integer := 8;

   procedure Init;

   procedure Select_Action(Pred_Class : Integer; Target_Range : Vec3.F; Eps : Vec3.F; Action : out Integer);

   procedure Update_Q(Pred_Class : Integer; Target_Range : Vec3.F; Action : Integer; Reward : Vec3.F);

   procedure Best_Action(Pred_Class : Integer; Target_Range : Vec3.F; Action : out Integer);
end RL;
