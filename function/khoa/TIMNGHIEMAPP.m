classdef timnghiemapp < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure               matlab.ui.Figure
        UIAxes                 matlab.ui.control.UIAxes
        PTLabel                matlab.ui.control.Label
        PTEditField            matlab.ui.control.EditField
        GLabel                 matlab.ui.control.Label
        GEditField             matlab.ui.control.EditField
        ALabel                 matlab.ui.control.Label
        AEditField             matlab.ui.control.NumericEditField
        BLabel                 matlab.ui.control.Label
        BEditField             matlab.ui.control.NumericEditField
        SaiSoLabel             matlab.ui.control.Label
        SaiSoEditField         matlab.ui.control.NumericEditField
        PhuongPhapLabel        matlab.ui.control.Label
        PhuongPhapDropDown     matlab.ui.control.DropDown
        RunButton              matlab.ui.control.Button
        KetQuaLabel            matlab.ui.control.Label
        KetQuaEditField        matlab.ui.control.NumericEditField
        SoLanLapLabel          matlab.ui.control.Label
        SoLanLapEditField      matlab.ui.control.NumericEditField
    end


    methods (Access = private)

        function resetKetQua(app)
            app.KetQuaEditField.Value = NaN;
            app.SoLanLapEditField.Value = NaN;
        end

        % Doc chuoi ham so -> function handle (tu them dau . cho * / ^)
        function [fh, ok] = docHam(app, str, ten)
            fh = [];
            ok = false;
            if isempty(str)
                uialert(app.UIFigure, sprintf('Chưa nhập %s. Ví dụ: x - sin(x) - 0.25', ten), 'Thiếu dữ liệu');
                return;
            end
            try
                s = regexprep(str, '(?<!\.)([\*/\^])', '.$1');
                fh = str2func(['@(x) ' s]);
                v = fh(1);
                if ~isnumeric(v) || ~isscalar(v)
                    error('Kết quả không phải một số.');
                end
                ok = true;
            catch
                uialert(app.UIFigure, sprintf('Không đọc được %s. Ví dụ: x - sin(x) - 0.25', ten), 'Lỗi hàm số');
            end
        end

        function veDoThi(app, fx, a, b, c, method)
            ax = app.UIAxes;
            cla(ax);
            hold(ax, 'on');
            if method == 2
                % Phuong phap lap: giao diem cua y = g(x) va y = x
                fplot(ax, fx, [a b], 'b-');
                plot(ax, [a b], [a b], 'k--');
                plot(ax, c, fx(c), 'ro', 'MarkerFaceColor', 'r');
                legend(ax, {'y = g(x)', 'y = x', 'Nghiệm'}, 'Location', 'best');
                title(ax, 'Phương pháp lặp: giao điểm y = g(x) và y = x');
            else
                fplot(ax, fx, [a b], 'b-');
                plot(ax, [a b], [0 0], 'k--');
                plot(ax, c, fx(c), 'ro', 'MarkerFaceColor', 'r');
                legend(ax, {'y = f(x)', 'y = 0', 'Nghiệm'}, 'Location', 'best');
                title(ax, 'Đồ thị hàm số và nghiệm');
            end
            grid(ax, 'on');
            hold(ax, 'off');
        end

        function tinhNghiem(app)
            resetKetQua(app);

            a = app.AEditField.Value;
            b = app.BEditField.Value;
            saiso = app.SaiSoEditField.Value;
            method = app.PhuongPhapDropDown.Value;

            if ~isfinite(a) || ~isfinite(b) || ~isfinite(saiso)
                uialert(app.UIFigure, 'Khoảng [a,b] và sai số phải là các số hữu hạn.', 'Lỗi dữ liệu');
                return;
            end

            % Phuong phap lap dung g(x), cac phuong phap con lai dung f(x)
            if method == 2
                [fx, ok] = docHam(app, strtrim(app.GEditField.Value), 'hàm lặp g(x)');
            else
                [fx, ok] = docHam(app, strtrim(app.PTEditField.Value), 'phương trình f(x)');
            end
            if ~ok
                return;
            end

            try
                switch method
                    case 1
                        [c, n, e] = chiadoi(fx, a, b, saiso);
                    case 2
                        [c, n, e] = lap(fx, a, b, saiso);
                    case 3
                        [c, n, e] = tieptuyen(fx, a, b, saiso);
                end
            catch ME
                uialert(app.UIFigure, ME.message, 'Lỗi khi tính');
                return;
            end

            if ~isempty(e)
                uialert(app.UIFigure, e, 'Không tìm được nghiệm');
                return;
            end

            app.KetQuaEditField.Value = c;
            app.SoLanLapEditField.Value = n;
            veDoThi(app, fx, a, b, c, method);
        end
    end


    % Callbacks that handle component events
    methods (Access = private)

        % Button pushed function: RunButton
        function RunButtonPushed(app, event)
            tinhNghiem(app);
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 860 540];
            app.UIFigure.Name = 'Tìm nghiệm phương trình';

            % Create UIAxes
            app.UIAxes = uiaxes(app.UIFigure);
            title(app.UIAxes, 'Đồ thị hàm số')
            xlabel(app.UIAxes, 'x')
            ylabel(app.UIAxes, 'y')
            app.UIAxes.Position = [430 90 400 400];

            % Create PTLabel / PTEditField
            app.PTLabel = uilabel(app.UIFigure);
            app.PTLabel.Position = [20 470 150 22];
            app.PTLabel.Text = 'Nhập phương trình f(x)';

            app.PTEditField = uieditfield(app.UIFigure, 'text');
            app.PTEditField.Position = [180 465 220 30];
            app.PTEditField.Value = 'x - sin(x) - 0.25';

            % Create GLabel / GEditField
            app.GLabel = uilabel(app.UIFigure);
            app.GLabel.Position = [20 420 150 22];
            app.GLabel.Text = 'Hàm lặp g(x) (cho PP lặp)';

            app.GEditField = uieditfield(app.UIFigure, 'text');
            app.GEditField.Position = [180 415 220 30];
            app.GEditField.Value = 'sin(x) + 0.25';

            % Create ALabel / AEditField
            app.ALabel = uilabel(app.UIFigure);
            app.ALabel.Position = [20 370 150 22];
            app.ALabel.Text = 'Khoảng phân ly: a';

            app.AEditField = uieditfield(app.UIFigure, 'numeric');
            app.AEditField.Position = [180 365 100 30];
            app.AEditField.Value = 1;

            % Create BLabel / BEditField
            app.BLabel = uilabel(app.UIFigure);
            app.BLabel.Position = [20 320 150 22];
            app.BLabel.Text = 'Khoảng phân ly: b';

            app.BEditField = uieditfield(app.UIFigure, 'numeric');
            app.BEditField.Position = [180 315 100 30];
            app.BEditField.Value = 2;

            % Create SaiSoLabel / SaiSoEditField
            app.SaiSoLabel = uilabel(app.UIFigure);
            app.SaiSoLabel.Position = [20 270 150 22];
            app.SaiSoLabel.Text = 'Nhập sai số cho phép';

            app.SaiSoEditField = uieditfield(app.UIFigure, 'numeric');
            app.SaiSoEditField.ValueDisplayFormat = '%g';
            app.SaiSoEditField.Position = [180 265 100 30];
            app.SaiSoEditField.Value = 0.005;

            % Create PhuongPhapLabel / PhuongPhapDropDown
            app.PhuongPhapLabel = uilabel(app.UIFigure);
            app.PhuongPhapLabel.Position = [20 220 150 22];
            app.PhuongPhapLabel.Text = 'Chọn phương pháp';

            app.PhuongPhapDropDown = uidropdown(app.UIFigure);
            app.PhuongPhapDropDown.Items = {'Chia đôi', 'Lặp', 'Newton (tiếp tuyến)'};
            app.PhuongPhapDropDown.ItemsData = [1 2 3];
            app.PhuongPhapDropDown.Position = [180 215 220 30];
            app.PhuongPhapDropDown.Value = 1;

            % Create RunButton
            app.RunButton = uibutton(app.UIFigure, 'push');
            app.RunButton.ButtonPushedFcn = createCallbackFcn(app, @RunButtonPushed, true);
            app.RunButton.Position = [180 160 120 35];
            app.RunButton.Text = 'Run';

            % Create KetQuaLabel / KetQuaEditField
            app.KetQuaLabel = uilabel(app.UIFigure);
            app.KetQuaLabel.Position = [20 100 150 22];
            app.KetQuaLabel.Text = 'Kết quả nghiệm';

            app.KetQuaEditField = uieditfield(app.UIFigure, 'numeric');
            app.KetQuaEditField.ValueDisplayFormat = '%.8f';
            app.KetQuaEditField.Editable = 'off';
            app.KetQuaEditField.Position = [180 95 220 30];

            % Create SoLanLapLabel / SoLanLapEditField
            app.SoLanLapLabel = uilabel(app.UIFigure);
            app.SoLanLapLabel.Position = [20 50 150 22];
            app.SoLanLapLabel.Text = 'Số lần lặp';

            app.SoLanLapEditField = uieditfield(app.UIFigure, 'numeric');
            app.SoLanLapEditField.ValueDisplayFormat = '%d';
            app.SoLanLapEditField.Editable = 'off';
            app.SoLanLapEditField.Position = [180 45 220 30];

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = timnghiemapp

            % Create UIFigure and components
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
