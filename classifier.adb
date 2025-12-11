-- classifier.adb
-- body of the calssifier package

with Vec3;
with Missile;
with Ada.Numerics.Elementary_Functions;
use Ada.Numerics.Elementary_Functions;

use type Vec3.F;

package body Classifier is

   -- get the features and normalize them for the classifier to better understand
   function Extract_Features(M : Missile.State) return Feature_Vector is
      X : Feature_Vector;
      Speed : Vec3.F := Vec3.Norm(M.Vel); 
   begin
      -- vecitcal vector
      X(1) := M.Vel.Z * 0.01; 

      -- current altitude
      X(2) := M.Pos.Z * 0.0002; 

      -- current speed
      X(3) := Speed * 0.001; 

      -- Bias
      X(4) := 1.0; 
      X(5) := 0.0;
      X(6) := 0.0;

      return X;
   end Extract_Features;

   -- initialize the model
   procedure Init(M : out Model) is
   begin
      for c in 1 .. Num_Classes loop
         for f in 1 .. Feature_Dim loop
            M.W(c,f) := Vec3.F(0.0);
         end loop;
      end loop;
   end Init;

   -- softmax gets the probablity distribution of the classes 
   procedure Softmax(Z : in Logit_Vector; OutP : out Logit_Vector) is
      SumExp  : Float := 0.0;
      Max_Val : Float := -1.0e20;
      Val     : Float;
   begin
      -- find max value in Z to avoid overflow
      for i in Z'Range loop
         if Float(Z(i)) > Max_Val then Max_Val := Float(Z(i)); end if;
      end loop;

      -- computes softmax
      for i in Z'Range loop
         Val := Exp(Float(Z(i)) - Max_Val);
         OutP(i) := Vec3.F(Val);
         SumExp := SumExp + Val;
      end loop;

      -- not divide by 0
      if SumExp < 1.0e-9 then SumExp := 1.0e-9; end if;

      -- normalize the output of the softmax
      for i in Z'Range loop
         OutP(i) := OutP(i) / Vec3.F(SumExp);
      end loop;
   end Softmax;

   -- predict the class
   procedure Predict(M : in Model; X : in Feature_Vector; Class_Index : out Integer) is
      -- : Logit Vector
      Z    : Logit_Vector;
      P    : Logit_Vector;
      MaxP : Vec3.F := Vec3.F(-1.0);
   begin
      -- predict class starts at 0
      Class_Index := 0;

      -- compute the logit vector
      for c in 1 .. Num_Classes loop
         Z(c) := Vec3.F(0.0);
         for f in 1 .. Feature_Dim loop
            Z(c) := Z(c) + M.W(c,f) * X(f);
         end loop;
      end loop;

      -- find the probability distribution
      Softmax(Z, P);

      -- find the class with the highest probability and return that class
      for c in 1 .. Num_Classes loop
         if P(c) > MaxP then
            MaxP := P(c);
            Class_Index := c - 1;
         end if;
      end loop;
   end Predict;

   -- train the model using gradient descent
   procedure Train_Step(
      -- get the current model we are training and the feature vector
      M      : in out Model;
      X      : in Feature_Vector;
      True_C : in Integer;
      LR     : in Vec3.F := 0.1) is
      Z : Logit_Vector;
      P : Logit_Vector;
   begin
      -- compute the logit vector
      for c in 1 .. Num_Classes loop
         Z(c) := Vec3.F(0.0);
         for f in 1 .. Feature_Dim loop
            Z(c) := Z(c) + M.W(c,f) * X(f);
         end loop;
      end loop;

      -- find the probability distribution
      Softmax(Z, P);

      -- update the weights using gradient descent
      for c in 1 .. Num_Classes loop
         declare
            Target : Vec3.F := (if c = True_C + 1 then Vec3.F(1.0) else Vec3.F(0.0));
            Err    : Vec3.F := P(c) - Target;
         begin
            for f in 1 .. Feature_Dim loop
               M.W(c,f) := M.W(c,f) - LR * Err * X(f);
            end loop;
         end;
      end loop;
   end Train_Step;

end Classifier;