with Ada.Numerics.Float_Random; use Ada.Numerics.Float_Random;
with Ada.Numerics.Elementary_Functions; use Ada.Numerics.Elementary_Functions;
with Missile; use Missile;
with Vec3; use Vec3;
with Classifier;

package body RL is
   
   -- this is the random in ada
   Gen : Generator;

   -- Create the Q table for decision making
   type QRow is array (0 .. 2) of Vec3.F;
   type QTable is array (0 .. 2, 0 .. Range_Bins - 1) of QRow;
   Q : QTable;

   -- hyperparameters
   Alpha : constant Vec3.F := 0.6;
   Gamma : constant Vec3.F := 0.95;
   Epsilon_Init : constant Vec3.F := 1.0;
   Epsilon_Min  : constant Vec3.F := 0.02;

   -- create the inital q table and begin to train the model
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

   -- convert the range to the proper bin (this is to not allow scaling issues)
   -- basically it would give a crazy number like -885 million as the prediction due to range not 
   -- being binned and scaling the expononent to have exponential growth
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

   -- make sure the class is within the bounds for the reason stated over the bin.
   -- ensures it is either a 0,1,2 class
   function Clamp_Class(C : Integer) return Integer is
   begin
      if C < 0 then return 0;
      elsif C > 2 then return 2;
      else return C;
      end if;
   end Clamp_Class;

   -- select the action based on the epsilon greedy policy
   procedure Select_Action(Pred_Class : Integer; Target_Range : Vec3.F; Eps : Vec3.F; Action : out Integer) is
      -- randomly generate the vector
      p : Vec3.F := Vec3.F(Random(Gen));
      -- set the big
      rbin : Integer := Range_To_Bin(Target_Range);
      -- this is to ensure its a valid class
      Safe_Class : Integer := Clamp_Class(Pred_Class);
      -- set the best index and q value
      best_idx : Integer := 0;
      best_q   : Vec3.F;
   begin
      best_q := Q(Safe_Class, rbin)(0);

      -- if the random number is less than epsilon then choose a random action
      -- this is for the start of the training
      if p < Eps then
         Action := Integer(Float'Floor(3.0 * Random(Gen)));
         if Action > 2 then Action := 2; end if;
         return;
      else
         -- choose the best action based on the q table and update the q table based on results
         for i in 0 .. 2 loop
            if Q(Safe_Class, rbin)(i) > best_q then
               best_q := Q(Safe_Class, rbin)(i);
               best_idx := i;
            end if;
         end loop;
         Action := best_idx;
      end if;
   end Select_Action;

   -- update the q table based on the reward received from interception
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