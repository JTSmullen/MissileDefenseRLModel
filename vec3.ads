package Vec3 is
   type F is digits 6;
   type Vec3 is record X, Y, Z : F; end record;
   function Add (A, B : Vec3) return Vec3;
   function Sub (A, B : Vec3) return Vec3;
   function Scale (V : Vec3; S : F) return Vec3;
   function Dot (A, B : Vec3) return F;
   function Cross (A, B : Vec3) return Vec3;
   function Norm (A : Vec3) return F;
   function Unit (A : Vec3) return Vec3;
end Vec3;

