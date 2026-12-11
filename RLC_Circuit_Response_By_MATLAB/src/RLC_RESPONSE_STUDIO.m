classdef RLC_RESPONSE_STUDIO < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure                 matlab.ui.Figure
        SimulateButton           matlab.ui.control.Button
        CurrentAxes              matlab.ui.control.UIAxes
        VoltageAxes              matlab.ui.control.UIAxes
        CircuitParametersPanel   matlab.ui.container.Panel
        ResistanceLabel          matlab.ui.control.Label
        RField                   matlab.ui.control.NumericEditField
        InductanceHLabel         matlab.ui.control.Label
        LField                   matlab.ui.control.NumericEditField
        CapacitanceFLabel        matlab.ui.control.Label
        CField                   matlab.ui.control.NumericEditField
        OUTPUTSPanel             matlab.ui.container.Panel
        ResLabel                 matlab.ui.control.Label
        DampLabel                matlab.ui.control.Label
        QLabel                   matlab.ui.control.Label
        CondLabel                matlab.ui.control.Label
        SourceSettingsPanel      matlab.ui.container.Panel
        SourceTypeDropDownLabel  matlab.ui.control.Label
        SourceTypeDropDown       matlab.ui.control.DropDown
        AmplitudeVLabel          matlab.ui.control.Label
        AmpField                 matlab.ui.control.NumericEditField
        FrequencyHzLabel         matlab.ui.control.Label
        FreqField                matlab.ui.control.NumericEditField
        SimulationTimePanel      matlab.ui.container.Panel
        StartTimesLabel          matlab.ui.control.Label
        StartTimeField           matlab.ui.control.NumericEditField
        EndTimesLabel            matlab.ui.control.Label
        EndTimeField             matlab.ui.control.NumericEditField
        InitialConditionsPanel   matlab.ui.container.Panel
        InitialCurrenti0ALabel   matlab.ui.control.Label
        i0Field                  matlab.ui.control.NumericEditField
        InitialVoltageVc0VLabel  matlab.ui.control.Label
        vC0Field                 matlab.ui.control.NumericEditField
        RLCRESPONSESTUDIOLabel   matlab.ui.control.Label
        Designedbygroup4Label    matlab.ui.control.Label
    end


   properties (Access = private)
    Results table % Store simulation results for export
end



    methods (Access = private)

        % Button pushed function: SimulateButton
        function SimulateButtonPushed(app, event)
            % Get inputs
            R = app.RField.Value;
            L = app.LField.Value;
            C = app.CField.Value;
            A = app.AmpField.Value;
            f = app.FreqField.Value;
            i0 = app.i0Field.Value;
            vC0 = app.vC0Field.Value;
            t0 = app.StartTimeField.Value;
            tf = app.EndTimeField.Value;
            src = app.SourceTypeDropDown.Value;

            % Validate inputs
            if L <= 0 || C <= 0
                uialert(app.UIFigure, 'Inductance and capacitance must be greater than zero.', 'Invalid input');
                return
            end
            if R < 0
                uialert(app.UIFigure, 'Resistance cannot be negative.', 'Invalid input');
                return
            end
            if tf <= t0
                uialert(app.UIFigure, 'End time must be greater than start time.', 'Invalid input');
                return
            end

            % Define source function
            switch src
                case 'Step'
                    Vs = @(t) A*(t >= 0);
                case 'Sine'
                    Vs = @(t) A*sin(2*pi*f*t);
                case 'DC'
                    Vs = @(t) A*ones(size(t));
            end

            % State-space ODE for the series RLC circuit:
            % x1 = q (capacitor charge), x2 = i (loop current)
            % L*q'' + R*q' + q/C = Vs(t)
            odefun = @(t,x) [x(2); (Vs(t) - R*x(2) - x(1)/C)/L];
            x0 = [C*vC0; i0];

            % Solve ODE on a fixed time grid with tight tolerances
            % (the charge q is very small, so the default AbsTol is too loose)
            tspan = linspace(t0, tf, 2000);
            opts = odeset('RelTol', 1e-8, 'AbsTol', [1e-12 1e-12]);
            [tSol, X] = ode45(odefun, tspan, x0, opts);

            q  = X(:,1);
            i  = X(:,2);          % loop current
            vC = q / C;           % capacitor voltage
            vR = R * i;           % resistor voltage
            vL = Vs(tSol) - vR - vC;   % inductor voltage (KVL)

            % Store results
            app.Results = table(tSol, i, vR, vL, vC, 'VariableNames', {'t','i','vR','vL','vC'});

            % Plot current
            plot(app.CurrentAxes, tSol, i, 'LineWidth', 2);
            title(app.CurrentAxes, 'Current i(t)');
            xlabel(app.CurrentAxes, 'Time (s)');
            ylabel(app.CurrentAxes, 'Current (A)');
            grid(app.CurrentAxes, 'on');

            % Plot voltages
            plot(app.VoltageAxes, tSol, vR, tSol, vL, tSol, vC, 'LineWidth', 1.5);
            title(app.VoltageAxes, 'Voltages across R, L, C');
            xlabel(app.VoltageAxes, 'Time (s)');
            ylabel(app.VoltageAxes, 'Voltage (V)');
            legend(app.VoltageAxes, {'vR','vL','vC'});
            grid(app.VoltageAxes, 'on');

            % Resonance and damping calculations (series RLC)
            fr = 1/(2*pi*sqrt(L*C));         % Resonant frequency (Hz)
            zeta = (R/2)*sqrt(C/L);          % Damping factor
            if zeta > 0
                Q = 1/(2*zeta);              % Quality factor
            else
                Q = Inf;                     % lossless circuit (R = 0)
            end

            % Determine damping condition
            if abs(zeta - 1) < 1e-3
                cond = 'Critically Damped';
            elseif zeta < 1
                cond = 'Underdamped';
            else
                cond = 'Overdamped';
            end

            app.ResLabel.Text = sprintf('Resonant Freq: %.2f Hz', fr);
            app.DampLabel.Text = sprintf('Damping Factor: %.4f', zeta);
            app.QLabel.Text = sprintf('Q Factor: %.2f', Q);
            app.CondLabel.Text = ['Condition: ' cond];
        end
    end

    % App initialization and construction
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure
            app.UIFigure = uifigure;
            app.UIFigure.Color = [0.9412 0.9412 0.9412];
            app.UIFigure.Position = [100 100 914 822];
            app.UIFigure.Name = 'UI Figure';

            % Create SimulateButton
            app.SimulateButton = uibutton(app.UIFigure, 'push');
            app.SimulateButton.ButtonPushedFcn = createCallbackFcn(app, @SimulateButtonPushed, true);
            app.SimulateButton.BackgroundColor = [0.2 0.6 1];
            app.SimulateButton.FontName = 'Modern No. 20';
            app.SimulateButton.FontSize = 20;
            app.SimulateButton.FontWeight = 'bold';
            app.SimulateButton.FontColor = [1 1 1];
            app.SimulateButton.Position = [97 50 166 55];
            app.SimulateButton.Text = 'Simulate';

            % Create CurrentAxes
            app.CurrentAxes = uiaxes(app.UIFigure);
            title(app.CurrentAxes, 'Current vs Time')
            xlabel(app.CurrentAxes, 'Time (s)')
            ylabel(app.CurrentAxes, 'Current (A)')
            app.CurrentAxes.FontWeight = 'bold';
            app.CurrentAxes.Position = [408 507 454 228];

            % Create VoltageAxes
            app.VoltageAxes = uiaxes(app.UIFigure);
            title(app.VoltageAxes, 'Voltages Across R, L and C')
            xlabel(app.VoltageAxes, 'Time (s)')
            ylabel(app.VoltageAxes, 'Voltage (V)')
            app.VoltageAxes.FontWeight = 'bold';
            app.VoltageAxes.Position = [408 260 454 235];

            % Create CircuitParametersPanel
            app.CircuitParametersPanel = uipanel(app.UIFigure);
            app.CircuitParametersPanel.ForegroundColor = [0 0 0.502];
            app.CircuitParametersPanel.Title = '         Circuit Parameters';
            app.CircuitParametersPanel.BackgroundColor = [0.851 0.9216 0.9804];
            app.CircuitParametersPanel.FontName = 'Times New Roman';
            app.CircuitParametersPanel.FontWeight = 'bold';
            app.CircuitParametersPanel.FontSize = 22;
            app.CircuitParametersPanel.Position = [45 580 270 132];

            % Create ResistanceLabel
            app.ResistanceLabel = uilabel(app.CircuitParametersPanel);
            app.ResistanceLabel.HorizontalAlignment = 'right';
            app.ResistanceLabel.FontSize = 14;
            app.ResistanceLabel.FontWeight = 'bold';
            app.ResistanceLabel.Position = [3 77 104 22];
            app.ResistanceLabel.Text = ['Resistance (' char(937) ')'];

            % Create RField
            app.RField = uieditfield(app.CircuitParametersPanel, 'numeric');
            app.RField.HorizontalAlignment = 'center';
            app.RField.FontSize = 14;
            app.RField.FontWeight = 'bold';
            app.RField.Position = [179 73 74 26];
            app.RField.Value = 10;

            % Create InductanceHLabel
            app.InductanceHLabel = uilabel(app.CircuitParametersPanel);
            app.InductanceHLabel.HorizontalAlignment = 'right';
            app.InductanceHLabel.FontSize = 14;
            app.InductanceHLabel.FontWeight = 'bold';
            app.InductanceHLabel.Position = [2 43 102 22];
            app.InductanceHLabel.Text = 'Inductance (H)';

            % Create LField
            app.LField = uieditfield(app.CircuitParametersPanel, 'numeric');
            app.LField.HorizontalAlignment = 'center';
            app.LField.FontSize = 14;
            app.LField.FontWeight = 'bold';
            app.LField.Position = [179 39 74 26];
            app.LField.Value = 0.1;

            % Create CapacitanceFLabel
            app.CapacitanceFLabel = uilabel(app.CircuitParametersPanel);
            app.CapacitanceFLabel.HorizontalAlignment = 'right';
            app.CapacitanceFLabel.FontSize = 14;
            app.CapacitanceFLabel.FontWeight = 'bold';
            app.CapacitanceFLabel.Position = [3 8 110 22];
            app.CapacitanceFLabel.Text = 'Capacitance (F)';

            % Create CField
            app.CField = uieditfield(app.CircuitParametersPanel, 'numeric');
            app.CField.HorizontalAlignment = 'center';
            app.CField.FontSize = 14;
            app.CField.FontWeight = 'bold';
            app.CField.Position = [179 4 74 26];
            app.CField.Value = 0.0001;

            % Create OUTPUTSPanel
            app.OUTPUTSPanel = uipanel(app.UIFigure);
            app.OUTPUTSPanel.ForegroundColor = [0 0 0.502];
            app.OUTPUTSPanel.Title = '                       OUTPUTS';
            app.OUTPUTSPanel.BackgroundColor = [0.9804 0.949 0.851];
            app.OUTPUTSPanel.FontName = 'Times New Roman';
            app.OUTPUTSPanel.FontWeight = 'bold';
            app.OUTPUTSPanel.FontSize = 22;
            app.OUTPUTSPanel.Position = [452 85 410 147];

            % Create ResLabel
            app.ResLabel = uilabel(app.OUTPUTSPanel);
            app.ResLabel.FontSize = 14;
            app.ResLabel.FontWeight = 'bold';
            app.ResLabel.FontColor = [0.6 0 0];
            app.ResLabel.Position = [15 95 242 22];
            app.ResLabel.Text = 'Resonant Freq          :';

            % Create DampLabel
            app.DampLabel = uilabel(app.OUTPUTSPanel);
            app.DampLabel.FontSize = 14;
            app.DampLabel.FontWeight = 'bold';
            app.DampLabel.FontColor = [0.6 0 0];
            app.DampLabel.Position = [15 67 242 22];
            app.DampLabel.Text = 'Damping Factor        :';

            % Create QLabel
            app.QLabel = uilabel(app.OUTPUTSPanel);
            app.QLabel.FontSize = 14;
            app.QLabel.FontWeight = 'bold';
            app.QLabel.FontColor = [0.6 0 0];
            app.QLabel.Position = [15 38 242 22];
            app.QLabel.Text = 'Q Factor                     :';

            % Create CondLabel
            app.CondLabel = uilabel(app.OUTPUTSPanel);
            app.CondLabel.FontSize = 14;
            app.CondLabel.FontWeight = 'bold';
            app.CondLabel.FontColor = [0.6 0 0];
            app.CondLabel.Position = [15 10 242 22];
            app.CondLabel.Text = 'Damping Condition   :';

            % Create SourceSettingsPanel
            app.SourceSettingsPanel = uipanel(app.UIFigure);
            app.SourceSettingsPanel.ForegroundColor = [0 0 0.502];
            app.SourceSettingsPanel.Title = '           Source Settings';
            app.SourceSettingsPanel.BackgroundColor = [0.902 0.9804 0.902];
            app.SourceSettingsPanel.FontName = 'Times New Roman';
            app.SourceSettingsPanel.FontWeight = 'bold';
            app.SourceSettingsPanel.FontSize = 22;
            app.SourceSettingsPanel.Position = [44 414 271 132];

            % Create SourceTypeDropDownLabel
            app.SourceTypeDropDownLabel = uilabel(app.SourceSettingsPanel);
            app.SourceTypeDropDownLabel.HorizontalAlignment = 'center';
            app.SourceTypeDropDownLabel.FontSize = 14;
            app.SourceTypeDropDownLabel.FontWeight = 'bold';
            app.SourceTypeDropDownLabel.Position = [4 72 88 22];
            app.SourceTypeDropDownLabel.Text = 'Source Type';

            % Create SourceTypeDropDown
            app.SourceTypeDropDown = uidropdown(app.SourceSettingsPanel);
            app.SourceTypeDropDown.Items = {'Step', 'Sine', 'DC'};
            app.SourceTypeDropDown.FontSize = 14;
            app.SourceTypeDropDown.FontWeight = 'bold';
            app.SourceTypeDropDown.Position = [179 72 74 22];
            app.SourceTypeDropDown.Value = 'Step';

            % Create AmplitudeVLabel
            app.AmplitudeVLabel = uilabel(app.SourceSettingsPanel);
            app.AmplitudeVLabel.HorizontalAlignment = 'right';
            app.AmplitudeVLabel.FontSize = 14;
            app.AmplitudeVLabel.FontWeight = 'bold';
            app.AmplitudeVLabel.Position = [1 40 96 22];
            app.AmplitudeVLabel.Text = ' Amplitude (V)';

            % Create AmpField
            app.AmpField = uieditfield(app.SourceSettingsPanel, 'numeric');
            app.AmpField.HorizontalAlignment = 'center';
            app.AmpField.FontSize = 14;
            app.AmpField.FontWeight = 'bold';
            app.AmpField.Position = [179 41 74 22];
            app.AmpField.Value = 5;

            % Create FrequencyHzLabel
            app.FrequencyHzLabel = uilabel(app.SourceSettingsPanel);
            app.FrequencyHzLabel.HorizontalAlignment = 'right';
            app.FrequencyHzLabel.FontSize = 14;
            app.FrequencyHzLabel.FontWeight = 'bold';
            app.FrequencyHzLabel.Position = [-1 8 107 22];
            app.FrequencyHzLabel.Text = 'Frequency (Hz)';

            % Create FreqField
            app.FreqField = uieditfield(app.SourceSettingsPanel, 'numeric');
            app.FreqField.HorizontalAlignment = 'center';
            app.FreqField.FontSize = 14;
            app.FreqField.FontWeight = 'bold';
            app.FreqField.Position = [179 8 74 22];

            % Create SimulationTimePanel
            app.SimulationTimePanel = uipanel(app.UIFigure);
            app.SimulationTimePanel.ForegroundColor = [0 0 0.502];
            app.SimulationTimePanel.Title = '           Simulation Time';
            app.SimulationTimePanel.BackgroundColor = [1 0.9412 0.8588];
            app.SimulationTimePanel.FontName = 'Times New Roman';
            app.SimulationTimePanel.FontWeight = 'bold';
            app.SimulationTimePanel.FontSize = 22;
            app.SimulationTimePanel.Position = [44 140 271 107];

            % Create StartTimesLabel
            app.StartTimesLabel = uilabel(app.SimulationTimePanel);
            app.StartTimesLabel.HorizontalAlignment = 'right';
            app.StartTimesLabel.FontSize = 14;
            app.StartTimesLabel.FontWeight = 'bold';
            app.StartTimesLabel.Position = [1 46 94 22];
            app.StartTimesLabel.Text = 'Start Time (s)';

            % Create StartTimeField
            app.StartTimeField = uieditfield(app.SimulationTimePanel, 'numeric');
            app.StartTimeField.HorizontalAlignment = 'center';
            app.StartTimeField.FontSize = 14;
            app.StartTimeField.FontWeight = 'bold';
            app.StartTimeField.Position = [180 46 74 22];

            % Create EndTimesLabel
            app.EndTimesLabel = uilabel(app.SimulationTimePanel);
            app.EndTimesLabel.HorizontalAlignment = 'right';
            app.EndTimesLabel.FontSize = 14;
            app.EndTimesLabel.FontWeight = 'bold';
            app.EndTimesLabel.Position = [3 7 89 22];
            app.EndTimesLabel.Text = 'End Time (s)';

            % Create EndTimeField
            app.EndTimeField = uieditfield(app.SimulationTimePanel, 'numeric');
            app.EndTimeField.HorizontalAlignment = 'center';
            app.EndTimeField.FontSize = 14;
            app.EndTimeField.FontWeight = 'bold';
            app.EndTimeField.Position = [180 7 74 22];
            app.EndTimeField.Value = 0.05;

            % Create InitialConditionsPanel
            app.InitialConditionsPanel = uipanel(app.UIFigure);
            app.InitialConditionsPanel.ForegroundColor = [0 0 0.502];
            app.InitialConditionsPanel.Title = '          Initial Conditions';
            app.InitialConditionsPanel.BackgroundColor = [0.9294 0.902 0.9804];
            app.InitialConditionsPanel.FontName = 'Times New Roman';
            app.InitialConditionsPanel.FontWeight = 'bold';
            app.InitialConditionsPanel.FontSize = 22;
            app.InitialConditionsPanel.Position = [45 276 270 105];

            % Create InitialCurrenti0ALabel
            app.InitialCurrenti0ALabel = uilabel(app.InitialConditionsPanel);
            app.InitialCurrenti0ALabel.HorizontalAlignment = 'right';
            app.InitialCurrenti0ALabel.FontSize = 14;
            app.InitialCurrenti0ALabel.FontWeight = 'bold';
            app.InitialCurrenti0ALabel.Position = [8 44 141 22];
            app.InitialCurrenti0ALabel.Text = 'Initial Current i(0) (A)';

            % Create i0Field
            app.i0Field = uieditfield(app.InitialConditionsPanel, 'numeric');
            app.i0Field.HorizontalAlignment = 'center';
            app.i0Field.FontSize = 14;
            app.i0Field.FontWeight = 'bold';
            app.i0Field.Position = [179 44 74 22];

            % Create InitialVoltageVc0VLabel
            app.InitialVoltageVc0VLabel = uilabel(app.InitialConditionsPanel);
            app.InitialVoltageVc0VLabel.HorizontalAlignment = 'right';
            app.InitialVoltageVc0VLabel.FontSize = 14;
            app.InitialVoltageVc0VLabel.FontWeight = 'bold';
            app.InitialVoltageVc0VLabel.Position = [3 8 156 22];
            app.InitialVoltageVc0VLabel.Text = 'Initial Voltage Vc(0) (V)';

            % Create vC0Field
            app.vC0Field = uieditfield(app.InitialConditionsPanel, 'numeric');
            app.vC0Field.HorizontalAlignment = 'center';
            app.vC0Field.FontSize = 14;
            app.vC0Field.FontWeight = 'bold';
            app.vC0Field.Position = [179 8 74 22];

            % Create RLCRESPONSESTUDIOLabel
            app.RLCRESPONSESTUDIOLabel = uilabel(app.UIFigure);
            app.RLCRESPONSESTUDIOLabel.FontSize = 28;
            app.RLCRESPONSESTUDIOLabel.FontWeight = 'bold';
            app.RLCRESPONSESTUDIOLabel.FontColor = [0.851 0.3294 0.102];
            app.RLCRESPONSESTUDIOLabel.Position = [314 759 345 34];
            app.RLCRESPONSESTUDIOLabel.Text = 'RLC RESPONSE STUDIO';

            % Create Designedbygroup4Label
            app.Designedbygroup4Label = uilabel(app.UIFigure);
            app.Designedbygroup4Label.HorizontalAlignment = 'center';
            app.Designedbygroup4Label.FontName = 'Pristina';
            app.Designedbygroup4Label.FontSize = 20;
            app.Designedbygroup4Label.FontWeight = 'bold';
            app.Designedbygroup4Label.Position = [736 1 162 38];
            app.Designedbygroup4Label.Text = 'Designed by group 4';
        end
    end

    methods (Access = public)

        % Construct app
        function app = RLC_RESPONSE_STUDIO

            % Create and configure components
            createComponents(app)

            % Register the app with App Designer
            registerApp(app, app.UIFigure)

            if nargout == 0
                clear app
            end
        end

        % Code that executes before app deletion
        function delete(app)

            % Delete UIFigure when app is deleted
            delete(app.UIFigure)
        end
    end
end