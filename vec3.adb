with Ada.Numerics.Elementary_Functions; use Ada.Numerics.Elementary_Functions;

package body Vec3 is
   function Add (A, B : Vec3) return Vec3 is
   begin
      return (X => A.X + B.X, Y => A.Y + B.Y, Z => A.Z + B.Z);
   end Add;

   function Sub (A, B : Vec3) return Vec3 is
   begin
      return (X => A.X - B.X, Y => A.Y - B.Y, Z => A.Z - B.Z);
   end Sub;

   function Scale (V : Vec3; S : F) return Vec3 is
   begin
      return (X => V.X * S, Y => V.Y * S, Z => V.Z * S);
   end Scale;

   function Dot (A, B : Vec3) return F is
   begin
      return A.X * B.X + A.Y * B.Y + A.Z * B.Z;
   end Dot;

   function Cross (A, B : Vec3) return Vec3 is
   begin
      return (X => A.Y * B.Z - A.Z * B.Y,
              Y => A.Z * B.X - A.X * B.Z,
              Z => A.X * B.Y - A.Y * B.X);
   end Cross;

   function Norm (A : Vec3) return F is
   begin
      -- FIX: Cast F to Float for Sqrt, then cast back to F
      return F(Sqrt(Float(Dot(A, A))));
   end Norm;

   function Unit(A : Vec3) return Vec3 is  
      N : F := Norm(A);
   begin 
      -- FIX: Use 1.0e-6 (Float literal) instead of 1E-6 (Integer literal)
      if N < 1.0e-6 then 
         return (0.0, 0.0, 0.0); 
      else 
         return Scale(A, 1.0 / N); 
      end if; 
   end Unit;
end Vec3;