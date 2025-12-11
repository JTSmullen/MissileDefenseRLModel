package body Interceptor is

   procedure Init(S : out State; Kind : Interceptor_Type) is
   begin
      -- starting position of the missile and how long it is in flight
      S.Pos := (X => 0.0, Y => 0.0, Z => 0.0);
      S.Time_Alive := 0.0;
      S.Kind := Kind;

      -- stats of each kind of interceptor
      case Kind is
         -- Standard Interceptor stats
         when Standard =>
            S.Vel := (X => 0.0, Y => 0.0, Z => 0.0); 
            S.Max_Speed := 320.0;     
            S.Max_G     := 135.0;      
            S.Fuel      := 15.0; 
     
         -- Fast interceptor stats
         when Fast =>
            S.Vel := (X => 0.0, Y => 0.0, Z => 0.0);
            S.Max_Speed := 1200.0;    
            S.Max_G     := 350.0;     
            S.Fuel      := 8.0;    

         -- Agile overkill for each type stats
         when Agile =>
            S.Vel := (X => 0.0, Y => 0.0, Z => 0.0);
            S.Max_Speed := 800.0;     
            S.Max_G     := 400.0;
            S.Fuel      := 8.0;      
      end case;
   end Init;

   -- update the state of the missile
   procedure Update(S : in out State; Cmd : Vec3.Vec3; Dt : F) is
      Current_Speed : F := Norm(S.Vel);
      Dir           : Vec3.Vec3;
      Accel_Cmd     : Vec3.Vec3;
      Launch_Dir    : Vec3.Vec3;
   begin
      S.Time_Alive := S.Time_Alive + Dt;

      if S.Time_Alive < S.Fuel then
         if Current_Speed < S.Max_Speed then
            -- launch the missile in a good direction for the intercept
            if Current_Speed < 20.0 then
               if Norm(Cmd) > 0.001 then
                  Launch_Dir := Unit(Cmd);
               else
                  Launch_Dir := (0.0, 0.0, 1.0); 
               end if;
               S.Vel := Add(S.Vel, Scale(Launch_Dir, 400.0 * Dt)); 
            else
               -- move the missile forward
               Dir := Unit(S.Vel);
               S.Vel := Add(S.Vel, Scale(Dir, 400.0 * Dt));
            end if;
         end if;
      -- scale the velocity to slow down the missile the longer its alive
      else
         S.Vel := Scale(S.Vel, 0.995); 
      end if;

      -- get the apn command and apply it to the interceptor
      if Norm(Cmd) > S.Max_G then
         Accel_Cmd := Scale(Unit(Cmd), S.Max_G);
      else
         Accel_Cmd := Cmd;
      end if;

      -- update the final positions
      S.Vel := Add(S.Vel, Scale(Accel_Cmd, Dt));
      S.Pos := Add(S.Pos, Scale(S.Vel, Dt));
   end Update;
end Interceptor;