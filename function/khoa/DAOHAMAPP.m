classdef daohamapp < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure               matlab.ui.Figure
        KieuNhapLabel          matlab.ui.control.Label
        KieuNhapDropDown       matlab.ui.control.DropDown
        XLabel                 matlab.ui.control.Label
        XEditField             matlab.ui.control.EditField
        YLabel                 matlab.ui.control.Label
        YEditField             matlab.ui.control.EditField
        HamLabel               matlab.ui.control.Label
        HamEditField           matlab.ui.control.EditField
        HLabel                 matlab.ui.control.Label
        HEditField             matlab.ui.control.NumericEditField
        SaiSoLabel             matlab.ui.control.Label
        SaiSoDropDown          matlab.ui.control.DropDown
        PhuongPhapLabel        matlab.ui.control.Label
        PhuongPhapDropDown     matlab.ui.control.DropDown
        X0Label                matlab.ui.control.Label
        X0EditField            matlab.ui.control.NumericEditField
        RunButton              matlab.ui.control.Button
        KetQuaLabel            matlab.ui.control.Label
        KetQuaEditField        matlab.ui.control.NumericEditField
        GhiChuLabel            matlab.ui.control.Label
    end


    methods (Access = private)

        function resetKetQua(app)
            app.KetQuaEditField.Value = NaN;
            app.GhiChuLabel.Text = '';
        end

        % Doc chuoi "0.1 0.3, 0.5" -> mang so (khong dung eval)
        function v = docMang(app, str) %#ok<INUSL>
            str = strtrim(str);
            if isempty(str)
                v = [];
                return;
            end
            v = str2double(regexp(str, '[\s,;]+', 'split'));
        end

        % Doc chuoi ham so -> function handle (tu them dau . cho * / ^)
        function [fh, ok] = docHam(app, str)
            fh = [];
            ok = false;
            if isempty(str)
                uialert(app.UIFigure, 'Chưa nhập hàm số. Ví dụ: x^3', 'Thiếu dữ liệu');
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
                uialert(app.UIFigure, 'Không đọc được hàm số. Ví dụ: x^3 hoặc sin(x)', 'Lỗi hàm số');
            end
        end

        function capNhatKhaDung(app)
            if app.KieuNhapDropDown.Value == 1
                % Nhap bang (x, y)
                app.XEditField.Enable = 'on';
                app.YEditField.Enable = 'on';
                app.HamEditField.Enable = 'off';
                app.HEditField.Enable = 'off';
            else
                % Nhap ham so + buoc h
                app.XEditField.Enable = 'off';
                app.YEditField.Enable = 'off';
                app.HamEditField.Enable = 'on';
                app.HEditField.Enable = 'on';
            end
        end

        function tinhDaoHam(app)
            resetKetQua(app);

            mode = app.KieuNhapDropDown.Value;
            method = app.PhuongPhapDropDown.Value;
            order = app.SaiSoDropDown.Value;
            x0 = app.X0EditField.Value;

            if ~isscalar(x0) || ~isfinite(x0)
                uialert(app.UIFigure, 'Giá trị cần tính đạo hàm phải là một số hữu hạn.', 'Lỗi dữ liệu');
                return;
            end

            try
                if mode == 1
                    xa = docMang(app, app.XEditField.Value);
                    ya = docMang(app, app.YEditField.Value);
                    if isempty(xa) || any(~isfinite(xa))
                        uialert(app.UIFigure, 'Dữ liệu x không hợp lệ hoặc đang trống. Hãy nhập các số cách nhau bởi dấu cách hoặc dấu phẩy.', 'Lỗi dữ liệu X');
                        return;
                    end
                    if isempty(ya) || any(~isfinite(ya))
                        uialert(app.UIFigure, 'Dữ liệu y không hợp lệ hoặc đang trống. Hãy nhập các số cách nhau bởi dấu cách hoặc dấu phẩy.', 'Lỗi dữ liệu Y');
                        return;
                    end
                    [d, e] = daohamBang(xa, ya, x0, method, order);
                else
                    [fx, ok] = docHam(app, strtrim(app.HamEditField.Value));
                    if ~ok
                        return;
                    end
                    h = app.HEditField.Value;
                    [d, e] = daohamHam(fx, x0, h, method, order);
                end
            catch ME
                uialert(app.UIFigure, ME.message, 'Lỗi khi tính');
                return;
            end

            if ~isempty(e)
                uialert(app.UIFigure, e, 'Không tính được đạo hàm');
                return;
            end

            app.KetQuaEditField.Value = d;

            % Xap xi trung tam trong giao trinh chi co cong thuc O(h^2)
            if strcmp(method, 'trungtam') && order == 1
                app.GhiChuLabel.Text = 'Lưu ý: xấp xỉ trung tâm chỉ có công thức O(h^2) nên kết quả được tính bằng O(h^2).';
            end
        end
    end


    % Callbacks that handle component events
    methods (Access = private)

        % Value changed function: KieuNhapDropDown
        function KieuNhapDropDownValueChanged(app, event)
            capNhatKhaDung(app);
        end

        % Button pushed function: RunButton
        function RunButtonPushed(app, event)
            tinhDaoHam(app);
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 860 520];
            app.UIFigure.Name = 'Tính gần đúng đạo hàm';

            % Kieu nhap lieu
            app.KieuNhapLabel = uilabel(app.UIFigure);
            app.KieuNhapLabel.Position = [20 470 160 22];
            app.KieuNhapLabel.Text = 'Kiểu nhập dữ liệu';

            app.KieuNhapDropDown = uidropdown(app.UIFigure);
            app.KieuNhapDropDown.Items = {'Bảng dữ liệu (x, y)', 'Hàm số f(x) + bước h'};
            app.KieuNhapDropDown.ItemsData = [1 2];
            app.KieuNhapDropDown.ValueChangedFcn = createCallbackFcn(app, @KieuNhapDropDownValueChanged, true);
            app.KieuNhapDropDown.Position = [190 465 220 30];
            app.KieuNhapDropDown.Value = 1;

            % Nhap du lieu x
            app.XLabel = uilabel(app.UIFigure);
            app.XLabel.Position = [20 420 160 22];
            app.XLabel.Text = 'Nhập dữ liệu x';

            app.XEditField = uieditfield(app.UIFigure, 'text');
            app.XEditField.Position = [190 415 400 30];
            app.XEditField.Value = '0.1 0.3 0.5 0.7 0.9';

            % Nhap du lieu y
            app.YLabel = uilabel(app.UIFigure);
            app.YLabel.Position = [20 370 160 22];
            app.YLabel.Text = 'Nhập dữ liệu y';

            app.YEditField = uieditfield(app.UIFigure, 'text');
            app.YEditField.Position = [190 365 400 30];
            app.YEditField.Value = '0.1002 0.3047 0.5236 0.7754 1.1198';

            % Nhap ham so
            app.HamLabel = uilabel(app.UIFigure);
            app.HamLabel.Position = [20 320 160 22];
            app.HamLabel.Text = 'Hoặc nhập hàm số f(x)';

            app.HamEditField = uieditfield(app.UIFigure, 'text');
            app.HamEditField.Position = [190 315 400 30];
            app.HamEditField.Value = 'x^3';

            % Nhap buoc h
            app.HLabel = uilabel(app.UIFigure);
            app.HLabel.Position = [20 270 160 22];
            app.HLabel.Text = 'Nhập bước h';

            app.HEditField = uieditfield(app.UIFigure, 'numeric');
            app.HEditField.ValueDisplayFormat = '%g';
            app.HEditField.Position = [190 265 120 30];
            app.HEditField.Value = 0.1;

            % Chon sai so
            app.SaiSoLabel = uilabel(app.UIFigure);
            app.SaiSoLabel.Position = [20 220 160 22];
            app.SaiSoLabel.Text = 'Chọn sai số';

            app.SaiSoDropDown = uidropdown(app.UIFigure);
            app.SaiSoDropDown.Items = {'O(h)', 'O(h^2)'};
            app.SaiSoDropDown.ItemsData = [1 2];
            app.SaiSoDropDown.Position = [190 215 220 30];
            app.SaiSoDropDown.Value = 1;

            % Chon phuong phap
            app.PhuongPhapLabel = uilabel(app.UIFigure);
            app.PhuongPhapLabel.Position = [20 170 160 22];
            app.PhuongPhapLabel.Text = 'Chọn phương pháp';

            app.PhuongPhapDropDown = uidropdown(app.UIFigure);
            app.PhuongPhapDropDown.Items = {'Xấp xỉ tiến', 'Xấp xỉ lùi', 'Xấp xỉ trung tâm'};
            app.PhuongPhapDropDown.ItemsData = {'tien', 'lui', 'trungtam'};
            app.PhuongPhapDropDown.Position = [190 165 220 30];
            app.PhuongPhapDropDown.Value = 'tien';

            % Nhap gia tri can tinh dao ham
            app.X0Label = uilabel(app.UIFigure);
            app.X0Label.Position = [20 120 160 22];
            app.X0Label.Text = 'Nhập giá trị cần tính đạo hàm';

            app.X0EditField = uieditfield(app.UIFigure, 'numeric');
            app.X0EditField.ValueDisplayFormat = '%g';
            app.X0EditField.Position = [190 115 120 30];
            app.X0EditField.Value = 0.5;

            % Run
            app.RunButton = uibutton(app.UIFigure, 'push');
            app.RunButton.ButtonPushedFcn = createCallbackFcn(app, @RunButtonPushed, true);
            app.RunButton.Position = [190 65 120 35];
            app.RunButton.Text = 'Run';

            % Ket qua
            app.KetQuaLabel = uilabel(app.UIFigure);
            app.KetQuaLabel.Position = [450 170 100 22];
            app.KetQuaLabel.Text = 'Kết quả';

            app.KetQuaEditField = uieditfield(app.UIFigure, 'numeric');
            app.KetQuaEditField.ValueDisplayFormat = '%.6f';
            app.KetQuaEditField.Editable = 'off';
            app.KetQuaEditField.Position = [550 165 200 30];

            % Ghi chu
            app.GhiChuLabel = uilabel(app.UIFigure);
            app.GhiChuLabel.WordWrap = 'on';
            app.GhiChuLabel.Position = [450 105 380 45];
            app.GhiChuLabel.Text = '';

            % Trang thai ban dau (kieu nhap bang x, y)
            capNhatKhaDung(app);

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = daohamapp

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
