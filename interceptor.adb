package body Interceptor is

   procedure Init(S : out State; Kind : Interceptor_Type) is
   begin
      S.Pos := (X => 0.0, Y => 0.0, Z => 0.0);
      S.Time_Alive := 0.0;
      S.Kind := Kind;

      case Kind is
         -- Action 0: Hypersonic killer
         when Standard =>
            S.Vel := (X => 0.0, Y => 0.0, Z => 0.0); 
            S.Max_Speed := 320.0;     
            S.Max_G     := 135.0;      
            S.Fuel      := 15.0; 
     
         -- Action 1: FAST Cruise missile Killer
         when Fast =>
            S.Vel := (X => 0.0, Y => 0.0, Z => 0.0);
            S.Max_Speed := 1200.0;    
            S.Max_G     := 350.0;     
            S.Fuel      := 8.0;    

         -- Action 2: Ballistic Killer
         when Agile =>
            S.Vel := (X => 0.0, Y => 0.0, Z => 0.0);
            S.Max_Speed := 800.0;     
            S.Max_G     := 400.0;
            S.Fuel      := 8.0;      
      end case;
   end Init;

   procedure Update(S : in out State; Cmd : Vec3.Vec3; Dt : F) is
      Current_Speed : F := Norm(S.Vel);
      Dir           : Vec3.Vec3;
      Accel_Cmd     : Vec3.Vec3;
      Launch_Dir    : Vec3.Vec3;
   begin
      S.Time_Alive := S.Time_Alive + Dt;

      if S.Time_Alive < S.Fuel then
         if Current_Speed < S.Max_Speed then
            -- SMART LAUNCH LOGIC
            if Current_Speed < 20.0 then
               if Norm(Cmd) > 0.001 then
                  Launch_Dir := Unit(Cmd);
               else
                  Launch_Dir := (0.0, 0.0, 1.0); 
               end if;
               S.Vel := Add(S.Vel, Scale(Launch_Dir, 400.0 * Dt)); 
            else
               -- Standard Motor Boost (Forward)
               Dir := Unit(S.Vel);
               S.Vel := Add(S.Vel, Scale(Dir, 400.0 * Dt));
            end if;
         end if;
      else
         S.Vel := Scale(S.Vel, 0.995); 
      end if;

      if Norm(Cmd) > S.Max_G then
         Accel_Cmd := Scale(Unit(Cmd), S.Max_G);
      else
         Accel_Cmd := Cmd;
      end if;

      S.Vel := Add(S.Vel, Scale(Accel_Cmd, Dt));
      S.Pos := Add(S.Pos, Scale(S.Vel, Dt));
   end Update;
end Interceptor;