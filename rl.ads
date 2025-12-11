-- rl.ads
-- this is the package for the RL agent

-- import the other packages
with Missile; use Missile;
with Classifier;
with Vec3; use Vec3;

package RL is
   -- global contraints on the rl agent
   Max_Range : constant Vec3.F := Vec3.F(Missile.Max_Init_Range);
   Range_Bins : constant Integer := 8;

   -- initialize the agent at nothing, will start with random policy
   procedure Init;

   -- select the best option based on the policy its created
   -- this starts with a random policy, but learns over time with rewards
   procedure Select_Action(Pred_Class : Integer; Target_Range : Vec3.F; Eps : Vec3.F; Action : out Integer);

   -- update the q table with the new rewards
   -- this q table will then be used to determine the next actions
   procedure Update_Q(Pred_Class : Integer; Target_Range : Vec3.F; Action : Integer; Reward : Vec3.F);

   -- this was the best action for a given state
   procedure Best_Action(Pred_Class : Integer; Target_Range : Vec3.F; Action : out Integer);
end RL;
