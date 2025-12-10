with Vec3;
with Missile;

package Classifier is

   -- Number of classes = 3 (Cruise, Ballistic, Maneuvering)
   Num_Classes : constant := 3;
   Feature_Dim : constant := 6; -- Pos(x,y,z) + Vel(x,y,z)

   type Feature_Vector is array (1 .. Feature_Dim) of Vec3.F;
   type Logit_Vector   is array (1 .. Num_Classes) of Vec3.F;
   type Weight_Matrix  is array (1 .. Num_Classes, 1 .. Feature_Dim) of Vec3.F;

   type Model is record
      W : Weight_Matrix;
   end record;

   procedure Init(M : out Model);

   procedure Predict(
      M : in Model;
      X : in Feature_Vector;
      Class_Index : out Integer);

   procedure Train_Step(
      M      : in out Model;
      X      : in Feature_Vector;
      True_C : in Integer;
      LR     : in Vec3.F := 0.1);

   function Extract_Features(M : Missile.State) return Feature_Vector;

end Classifier;
