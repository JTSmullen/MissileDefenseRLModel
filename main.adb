with Ada.Text_IO; use Ada.Text_IO;
with Ada.Real_Time; use Ada.Real_Time;
with Ada.Strings; use Ada.Strings;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with Vec3; use Vec3;
with Missile; use Missile;
with Interceptor; use Interceptor;
with APN; use APN;
with Classifier; use Classifier;
with RL; use RL;
with Ada.Numerics.Elementary_Functions; use Ada.Numerics.Elementary_Functions;

procedure Main is
   Hz_Sim       : constant Integer := 200;
   Dt           : constant Vec3.F := 1.0 / Vec3.F(Hz_Sim);
   Max_Episodes : constant Integer := 20000; -- Reduced slightly for speed, enough for convergence
   Max_Steps    : constant Integer := 2000; 
   Burn_In_Steps : constant Integer := 150; 
   Intercept_Radius : constant Vec3.F := 15.0; 

   Eps       : Vec3.F := 1.0;
   Eps_Decay : constant Vec3.F := 0.9995; 
   Eps_Min   : constant Vec3.F := 0.05;

   M : Missile.State;
   I : Interceptor.State;
   Cmd : Vec3.Vec3;
   Features : Classifier.Feature_Vector;
   
   Pred : Integer;
   Chosen_Action : Integer;
   
   Reward : Vec3.F;
   Recorded_Reward : Vec3.F;
   
   Current_Step : Integer; 
   Dist_Current : Vec3.F;
   Dist_Prev    : Vec3.F;
   Min_Dist     : Vec3.F;
   Did_Hit      : Boolean;
   Decision_Range : Vec3.F;

   -- FILE I/O VARIABLES
   Log_File : File_Type;
   Num_Demos : constant Integer := 100; -- Generating 100 flights
   Correct_Predictions : Integer := 0;
   Total_Predictions : Integer := 0;
   Accuracy : Vec3.F;
   Accuracy_File : File_Type;
   Training_Log_File : File_Type;

   -- Helper to clean up Float strings for CSV
   function CSV_F(Num : Vec3.F) return String is
   begin
      return Trim(Vec3.F'Image(Num), Side => Both);
   end CSV_F;

begin
   RL.Init;
   declare
      Cls : Classifier.Model;
   begin
      Classifier.Init(Cls);
      Put_Line("------------------------------------------------");
      Put_Line("PHASE 1: TRAINING AGENT (Please Wait...)");
      Put_Line("------------------------------------------------");

      Create(Training_Log_File, Out_File, "training_log.csv");
      Put_Line(Training_Log_File, "Episode,Reward,Epsilon,LearningRate");

      for ep in 1 .. Max_Episodes loop
         Init(M);
         Current_Step := 0;
         
         for k in 1 .. Burn_In_Steps loop
            Current_Step := Current_Step + 1;
            Update(M, Dt, Current_Step);
         end loop;

         Features := Classifier.Extract_Features(M);
         Classifier.Predict(Cls, Features, Pred); 
         Total_Predictions := Total_Predictions + 1;
         if Pred = Missile_Type'Pos(M.Kind) then
            Correct_Predictions := Correct_Predictions + 1;
         end if;
         Decision_Range := Vec3.F(Norm(M.Pos));
         RL.Select_Action(Pred, Decision_Range, Eps, Chosen_Action);

         if Eps > 0.5 then
            if Pred = 0 and Chosen_Action = 0 then Chosen_Action := 1; end if; 
            if Pred = 2 and Chosen_Action = 0 then Chosen_Action := 2; end if; 
         end if;

         Init(I, Interceptor.Interceptor_Type'Val(Chosen_Action));

         case Chosen_Action is
            when 0 => Recorded_Reward := -100.0;
            when 1 => Recorded_Reward := -250.0;
            when 2 => Recorded_Reward := -2250.0;
            when others => Recorded_Reward := 0.0;
         end case;

         Dist_Prev := Norm(Sub(M.Pos, I.Pos));
         Min_Dist  := Dist_Prev;
         Did_Hit   := False;

         for step in 1 .. (Max_Steps - Burn_In_Steps) loop
            Current_Step := Current_Step + 1;
            APN.Compute(I, M, Cmd);
            Update(M, Dt, Current_Step);
            Interceptor.Update(I, Cmd, Dt);

            Dist_Current := Norm(Sub(M.Pos, I.Pos));
            if Dist_Current < Min_Dist then Min_Dist := Dist_Current; end if;

            if Dist_Current <= Intercept_Radius then
               Reward := 10000.0; 
               Recorded_Reward := Recorded_Reward + Reward;
               Did_Hit := True;
               exit; 
            end if;

            if Dist_Current > Min_Dist + 20.0 then exit; end if;

            Reward := (Dist_Prev - Dist_Current); 
            Dist_Prev := Dist_Current;
            Recorded_Reward := Recorded_Reward + Reward;
         end loop;

         if not Did_Hit then
            Recorded_Reward := Recorded_Reward - 5000.0;
         end if;

         for k in 1 .. 10 loop
            Classifier.Train_Step(Cls, Features, Missile_Type'Pos(M.Kind), 0.05);
         end loop;

         RL.Update_Q(Pred, Decision_Range, Chosen_Action, Recorded_Reward);

         if Eps > Eps_Min then Eps := Eps * Eps_Decay; end if;

         if ep mod 1 = 0 then
             Put(Training_Log_File, Trim(Integer'Image(ep), Both) & ",");
             Put(Training_Log_File, CSV_F(Recorded_Reward) & ",");
             Put(Training_Log_File, CSV_F(Eps) & ",");
             Put_Line(Training_Log_File, "0.6");
         end if;

         if ep mod 1000 = 0 then
            Put_Line("Ep " & Integer'Image(ep) &
                     " | Rwd=" & Integer'Image(Integer(Recorded_Reward)) &
                     " | Eps=" & CSV_F(Eps));
         end if;
      end loop;
      Close(Training_Log_File);

      if Total_Predictions > 0 then
         Accuracy := Vec3.F(Correct_Predictions) / Vec3.F(Total_Predictions) * 100.0;
         Put_Line("Classifier Accuracy: " & CSV_F(Accuracy) & "%");

         Create(Accuracy_File, Out_File, "accuracy_report.csv");
         Put_Line(Accuracy_File, "Correct_Predictions,Total_Predictions,Accuracy_Percentage");
         Put(Accuracy_File, Trim(Integer'Image(Correct_Predictions), Side => Both) & ",");
         Put(Accuracy_File, Trim(Integer'Image(Total_Predictions), Side => Both) & ",");
         Put_Line(Accuracy_File, CSV_F(Accuracy));
         Close(Accuracy_File);
      else
         Put_Line("No predictions made, cannot calculate accuracy.");
      end if;

      Put_Line("------------------------------------------------");
      Put_Line("PHASE 2: GENERATING DATASET (flight_data.csv)");
      Put_Line("------------------------------------------------");

      Create(Log_File, Out_File, "flight_data.csv");
      -- Write Header
      Put_Line(Log_File, "Episode,Step,Target_Type,Interceptor_Type,M_X,M_Y,M_Z,I_X,I_Y,I_Z,Distance,Hit_Status");

      for demo in 1 .. Num_Demos loop
         Init(M);
         Current_Step := 0;
         
         -- Initial Burn-in
         for k in 1 .. Burn_In_Steps loop
            Current_Step := Current_Step + 1;
            Update(M, Dt, Current_Step);
         end loop;

         Features := Classifier.Extract_Features(M);
         Classifier.Predict(Cls, Features, Pred);
         Decision_Range := Vec3.F(Norm(M.Pos));
         RL.Best_Action(Pred, Decision_Range, Chosen_Action);
         
         Init(I, Interceptor.Interceptor_Type'Val(Chosen_Action));
         
         Min_Dist := Norm(Sub(M.Pos, I.Pos));
         Did_Hit := False;
         
         -- Simulation Loop for CSV Logging
         for step in 1 .. Max_Steps loop
            Current_Step := Current_Step + 1;
            APN.Compute(I, M, Cmd);
            Update(M, Dt, Current_Step);
            Interceptor.Update(I, Cmd, Dt);
            
            Dist_Current := Norm(Sub(M.Pos, I.Pos));
            
            -- Write to CSV
            Put(Log_File, Integer'Image(demo) & ",");
            Put(Log_File, Integer'Image(step) & ",");
            Put(Log_File, Missile_Type'Image(M.Kind) & ",");
            Put(Log_File, Interceptor_Type'Image(I.Kind) & ",");
            
            Put(Log_File, CSV_F(M.Pos.X) & "," & CSV_F(M.Pos.Y) & "," & CSV_F(M.Pos.Z) & ",");
            Put(Log_File, CSV_F(I.Pos.X) & "," & CSV_F(I.Pos.Y) & "," & CSV_F(I.Pos.Z) & ",");
            
            Put(Log_File, CSV_F(Dist_Current) & ",");
            
            if Dist_Current <= Intercept_Radius then
               Put_Line(Log_File, "HIT");
               Did_Hit := True;
               exit;
            else
               Put_Line(Log_File, "TRACKING");
            end if;

            if Dist_Current < Min_Dist then Min_Dist := Dist_Current; end if;
            if Dist_Current > Min_Dist + 50.0 then exit; end if;
         end loop;
         
         Put_Line("Saved Demo " & Integer'Image(demo) & 
                  " (" & Missile_Type'Image(M.Kind) & 
                  " vs " & Interceptor_Type'Image(I.Kind) & ")");
      end loop;

      Close(Log_File);
   end;
   Put_Line("Data generation complete. Check flight_data.csv");
end Main;