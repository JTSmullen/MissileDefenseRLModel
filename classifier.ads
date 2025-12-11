with Vec3;
with Missile;

package Classifier is

   -- the toatl number of classes it can be
   Num_Classes : constant := 3;

   -- this is the posisiton and velocity
   Feature_Dim : constant := 6;

   -- hyperparams
   type Feature_Vector is array (1 .. Feature_Dim) of Vec3.F;
   type Logit_Vector   is array (1 .. Num_Classes) of Vec3.F;
   type Weight_Matrix  is array (1 .. Num_Classes, 1 .. Feature_Dim) of Vec3.F;

   -- gives the model weights and matrix to predict
   type Model is record
      W : Weight_Matrix;
   end record;

   -- create the model at 0
   procedure Init(M : out Model);

   -- make a prediction based on the input
   procedure Predict(
      M : in Model;
      X : in Feature_Vector;
      Class_Index : out Integer);

   -- train the model on a single step
   -- starts off random until it learns based on the data
   procedure Train_Step(
      M      : in out Model;
      X      : in Feature_Vector;
      True_C : in Integer;
      LR     : in Vec3.F := 0.1);

   -- get the features of the incoming missile
   function Extract_Features(M : Missile.State) return Feature_Vector;

end Classifier;
