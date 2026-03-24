report 55500 "KOR App Info"
{
    ApplicationArea = All;
    Caption = 'KOR App Info';
    DefaultLayout = RDLC;
    RDLCLayout = './src/Report/RDLC/Rep55500.KORAppInfo.rdlc';
    UsageCategory = ReportsAndAnalysis;

    dataset
    {
        dataitem(PublishedApplication; "NAV App Installed App")
        {
            DataItemTableView = sorting("App ID");

            dataitem(Tables; AllObjWithCaption)
            {
                DataItemLink = "App Package ID" = field("Package ID");
                DataItemTableView = where("Object Type" = const(Table));

                column(Tables_ObjectID; "Object ID") { }
                column(Tables_ObjectName; "Object Name") { }
                column(Tables_ObjectCaption; "Object Caption") { }
                column(Tables_ObjectSubtype; "Object Subtype") { }
                column(Table_Description; CalculateTableDescription(Tables."Object ID")) { }

                dataitem(TableFields; Field)
                {
                    DataItemLink = "App Package ID" = field("App Package ID"), TableNo = field("Object ID");
                    DataItemTableView = sorting(TableNo, "No.");

                    column(TableFields_No_; "No.") { }
                    column(TableFields_No_Txt; TableFieldsNoTxt) { }
                    column(TableFields_Name; FieldName) { }
                    column(TableFields_Caption; "Field Caption") { }
                    column(TableFields_Name_Caption; TableFieldsNameCaption) { }
                    column(TableFields_Class; Class) { }
                    column(TableFields_Type; "Type Name") { }
                    column(TableFields_Len; Len) { }
                    column(TableFields_Enabled; Enabled) { }
                    column(TableFields_RelationTableNo; RelationTableNo) { }
                    column(TableFields_Obsoleted; ObsoleteState <> ObsoleteState::No) { }
                    column(TableFields_IsPartOfPrimaryKey; IsPartOfPrimaryKey) { }

                    trigger OnAfterGetRecord()
                    begin
                        TableFieldsNoTxt := Format(TableFields."No.");
                        if TableFields.IsPartOfPrimaryKey then
                            TableFieldsNoTxt := '(PK) ' + TableFieldsNoTxt;

                        TableFieldsNameCaption := TableFields.FieldName;
                        if TableFields."Field Caption" <> TableFields.FieldName then
                            TableFieldsNameCaption := TableFields.FieldName + ' \ ' + TableFields."Field Caption";
                    end;

                }
                dataitem(TableKey; "Key")
                {
                    DataItemLink = TableNo = field("Object ID");
                    DataItemTableView = sorting(TableNo, "No.");

                    column(TableKey_No_; "No.") { }
                    column(TableKey_Key; "Key") { }
                    column(TableKey_Enabled; Enabled) { }
                }
            }

            dataitem(TableExt; AllObjWithCaption)
            {
                DataItemLink = "App Package ID" = field("Package ID");
                DataItemTableView = where("Object Type" = const("TableExtension"));

                column(TableExt_ObjectID; TableExt."Object ID") { }
                column(TableExt_ObjectName; TableExt."Object Name") { }
                column(TableExt_ObjectCaption; TableExt."Object Caption") { }
                column(TableExt_ObjectSubtype; TableExt."Object Subtype") { }

                column(TableExt_OriginalName; GetTableName(TableExt."Object Subtype")) { }
                column(TableExtDescription; CalculateTableDescription(TableExt."Object ID")) { }

                dataitem(TableExtFields; Field)
                {
                    DataItemLink = "App Package ID" = field("App Package ID");
                    DataItemTableView = sorting(TableNo, "No.");
                    column(TableExtFields_No_; "No.") { }
                    column(TableExtFields_Name; FieldName) { }
                    column(TableExtFields_Caption; "Field Caption") { }
                    column(TableExtFields_Name_Caption; TableFieldsNameCaption) { }
                    column(TableExtFields_Class; Class) { }
                    column(TableExtFields_Type; "Type Name") { }
                    column(TableExtFields_Len; Len) { }
                    column(TableExtFields_Enabled; Enabled) { }
                    column(TableExtFields_RelationTableNo; RelationTableNo) { }
                    column(TableExtFields_Obsoleted; ObsoleteState <> ObsoleteState::No) { }
                    column(TableExtFields_IsPartOfPrimaryKey; IsPartOfPrimaryKey) { }

                    trigger OnPreDataItem()
                    begin
                        TableExtFields.SetFilter(TableNo, TableExt."Object Subtype");
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        TableFieldsNameCaption := TableExtFields.FieldName;
                        if TableExtFields."Field Caption" <> TableExtFields.FieldName then
                            TableFieldsNameCaption := TableExtFields.FieldName + ' \ ' + TableExtFields."Field Caption";
                    end;

                }
                dataitem(TableExtKey; "Key")
                {
                    DataItemLink = TableNo = field("Object ID");
                    DataItemTableView = sorting(TableNo, "No.");

                    column(TableExtKey_No_; "No.") { }
                    column(TableExtKey_Key; "Key") { }
                    column(TableExtKey_Enabled; Enabled) { }
                }
            }

            dataitem(Pages; AllObjWithCaption)
            {
                DataItemLink = "App Package ID" = field("Package ID");
                DataItemTableView = where("Object Type" = const(Page));

                column(Pages_ObjectID; "Object ID") { }
                column(Pages_ObjectName; "Object Name") { }
                column(Pages_ObjectCaption; "Object Caption") { }
                column(Pages_ObjectSubtype; "Object Subtype") { }
                column(Page_SourceTable; SourceTableTxt) { }
                dataitem(PageField; "Page Control Field")
                {
                    DataItemLink = PageNo = field("Object ID");
                    DataItemTableView = sorting(PageNo, ControlId);
                    column(PageField_ControlName; ControlName) { }
                    column(PageField_FieldNo; FieldNo) { }
                    column(PageField_Editable; Editable) { }
                    column(PageField_Visible; Visible) { }
                    trigger OnAfterGetRecord()
                    begin
                        PageField.Visible := LowerCase(PageField.Visible);
                        if not (PageField.Visible in ['true', 'false']) then PageField.Visible := 'condition';

                        PageField.Editable := LowerCase(PageField.Editable);
                        if not (PageField.Editable in ['true', 'false']) then PageField.Editable := 'condition';
                    end;
                }
                dataitem(PageAction; "Page Action")
                {
                    DataItemLink = "Page ID" = field("Object ID");
                    DataItemTableView = sorting("Page ID", "Action Index") where("Action Type" = const(1));
                    column(PageAction_ID; "Action ID") { }
                    column(PageAction_Index; "Action Index") { }
                    column(PageAction_Type; "Action Type") { }
                    column(PageAction_Subtype; "Action Subtype") { }
                    column(PageActionCaption; Caption) { }
                }
                trigger OnAfterGetRecord()
                var
                    PageMetadata: Record "Page Metadata";
                    AllObjWithCaption: Record AllObjWithCaption;
                begin
                    SourceTableTxt := '';
                    if not PageMetadata.Get(Pages."Object ID") then exit;
                    if not AllObjWithCaption.Get(AllObjWithCaption."Object Type"::Table, PageMetadata.SourceTable) then exit;
                    SourceTableTxt := StrSubstNo('(%1) %2', PageMetadata.SourceTable, AllObjWithCaption."Object Caption");
                end;
            }
            dataitem(PageExt; AllObjWithCaption)
            {
                DataItemLink = "App Package ID" = field("Package ID");
                DataItemTableView = where("Object Type" = const("PageExtension"));

                column(PageExt_ObjectID; "Object ID") { }
                column(PageExt_ObjectName; "Object Name") { }
                column(PageExt_ObjectCaption; "Object Caption") { }
                column(PageExt_ObjectSubtype; "Object Subtype") { }
                column(PageExt_SourcePage; PageExtSourceTableTxt) { }
                // dataitem(PageExtField; "Page Control Field")
                // {
                //     DataItemLink = PageNo = field("Object ID");
                //     DataItemTableView = sorting(PageNo, ControlId);
                //     column(PageExtField_ControlName; ControlName) { }
                //     column(PageExtField_FieldNo; FieldNo) { }
                //     column(PageExtField_Editable; Editable) { }
                //     column(PageExtField_Visible; Visible) { }
                //     trigger OnAfterGetRecord()
                //     begin
                //         PageField.Visible := LowerCase(PageField.Visible);
                //         if not (PageField.Visible in ['true', 'false']) then PageField.Visible := 'condition';

                //         PageField.Editable := LowerCase(PageField.Editable);
                //         if not (PageField.Editable in ['true', 'false']) then PageField.Editable := 'condition';
                //     end;
                // }
                // dataitem(PageExtAction; "Page Action")
                // {
                //     DataItemLink = "Page ID" = field("Object ID");
                //     DataItemTableView = sorting("Page ID", "Action Index");
                //     column(PageExtAction_ID; "Action ID") { }
                //     column(PageExtAction_Index; "Action Index") { }
                //     column(PageExtAction_Type; "Action Type") { }
                //     column(PageExtAction_Subtype; "Action Subtype") { }
                //     column(PageExtActionCaption; Caption) { }
                // }
                trigger OnAfterGetRecord()
                var
                    PageMetadata: Record "Page Metadata";
                    AllObjWithCaption: Record AllObjWithCaption;
                begin
                    PageExtSourceTableTxt := '';
                    PageMetadata.Setfilter(ID, PageExt."Object Subtype");
                    if not PageMetadata.FindFirst() then exit;
                    PageExtSourceTableTxt := StrSubstNo('(%1) %2', PageMetadata.ID, PageMetadata.Caption);
                end;
            }
            dataitem(Reports; AllObjWithCaption)
            {
                DataItemLink = "App Package ID" = field("Package ID");
                DataItemTableView = where("Object Type" = const(Report));

                column(Reports_ObjectID; "Object ID") { }
                column(Reports_ObjectName; "Object Name") { }
                column(Reports_ObjectCaption; "Object Caption") { }
                column(Reports_ObjectSubtype; "Object Subtype") { }
                column(Reports_SourceTable; SourceTableTxt) { }
                trigger OnAfterGetRecord()
                var
                    ReportMetadata: Record "Report Metadata";
                    AllObjWithCaption: Record AllObjWithCaption;
                begin
                    SourceTableTxt := '';
                    ReportMetadata.SetRange(ID, Reports."Object ID");
                    if not ReportMetadata.FindFirst() then exit;
                    if ReportMetadata.FirstDataItemTableID >= 2000000000 then exit;
                    if not AllObjWithCaption.Get(AllObjWithCaption."Object Type"::Table, ReportMetadata.FirstDataItemTableID) then exit;
                    SourceTableTxt := StrSubstNo('(%1) %2', ReportMetadata.FirstDataItemTableID, AllObjWithCaption."Object Caption");
                end;
            }
            dataitem(ReportExt; AllObjWithCaption)
            {
                DataItemLink = "App Package ID" = field("Package ID");
                DataItemTableView = where("Object Type" = const(ReportExtension));

                column(ReportExt_ObjectID; "Object ID") { }
                column(ReportExt_ObjectName; "Object Name") { }
                column(ReportExt_ObjectCaption; "Object Caption") { }
                column(ReportExt_ObjectSubtype; "Object Subtype") { }
                column(ReportExt_SourceReport; SourceReportTxt) { }
                trigger OnAfterGetRecord()
                var
                    ReportMetadata: Record "Report Metadata";
                    AllObjWithCaption: Record AllObjWithCaption;
                begin
                    SourceReportTxt := '';
                    ReportMetadata.SetFilter(ID, ReportExt."Object Subtype");
                    if not ReportMetadata.FindFirst() then exit;
                    if not AllObjWithCaption.Get(AllObjWithCaption."Object Type"::Report, ReportMetadata.ID) then exit;
                    SourceReportTxt := StrSubstNo('(%1) %2', ReportMetadata.ID, AllObjWithCaption."Object Caption");
                end;

            }
            dataitem(Codeunits; AllObjWithCaption)
            {
                DataItemLink = "App Package ID" = field("Package ID");
                DataItemTableView = where("Object Type" = const(Codeunit));

                column(Codeunits_ObjectID; "Object ID") { }
                column(Codeunits_ObjectName; "Object Name") { }
                column(Codeunits_ObjectCaption; "Object Caption") { }
                column(Codeunits_ObjectSubtype; "Object Subtype") { }
            }
            dataitem(Enums; AllObjWithCaption)
            {
                DataItemLink = "App Package ID" = field("Package ID");
                DataItemTableView = where("Object Type" = const(Enum));

                column(Enums_ObjectID; "Object ID") { }
                column(Enums_ObjectName; "Object Name") { }
                column(Enums_ObjectCaption; "Object Caption") { }
                column(Enums_ObjectSubtype; "Object Subtype") { }
            }
            dataitem(PermisionSet; AllObjWithCaption)
            {
                DataItemLink = "App Package ID" = field("Package ID");
                DataItemTableView = where("Object Type" = const(PermissionSet));

                column(PermisionSet_ObjectID; "Object ID") { }
                column(PermisionSet_ObjectName; "Object Name") { }
                column(PermisionSet_ObjectCaption; "Object Caption") { }
                column(PermisionSet_ObjectSubtype; "Object Subtype") { }
                dataitem(Permisions; "Metadata Permission")
                {
                    DataItemLink = "Role ID" = field("Object Name");
                    DataItemTableView = sorting("Object Type", "Object ID");
                    column(Permisions_ObjectType; "Object Type") { }
                    column(Permisions_ObjectID; "Object ID") { }
                    column(Permisions_ObjectName; "Object Name") { }
                    column(Permisions_Read; "Read Permission") { }
                    column(Permisions_Insert; "Insert Permission") { }
                    column(Permisions_Modify; "Modify Permission") { }
                    column(Permisions_Delete; "Delete Permission") { }
                    column(Permisions_Execute; "Execute Permission") { }
                }
            }
            trigger OnPreDataItem()
            begin
                // PublishedApplication.SetFilter("Package ID", 'cc51e1d9-f94e-4b85-81f3-e3dd0f6a0110');
                PublishedApplication.SetRange(Name, 'Elite Beauty Base Application');
            end;

        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }

    local procedure CalculateTableDescription(TableNo: Integer) Description: Text
    var
        TableMetadata: Record "Table Metadata";
    begin
        if not TableMetadata.Get(TableNo) then exit(Description);

        // Description := TableMetadata.FieldCaption(ID) + ': ' + format(TableMetadata.ID);
        // Description := TableMetadata.FieldCaption(Name) + ': ' + format(TableMetadata.Name);
        Description += TableMetadata.FieldCaption(DataPerCompany) + ': ' + format(TableMetadata.DataPerCompany);
        Description += ',' + TableMetadata.FieldCaption(TableType) + ': ' + format(TableMetadata.TableType);
        Description += ',' + TableMetadata.FieldCaption(ObsoleteState) + ': ' + format(TableMetadata.ObsoleteState);
        if TableMetadata.ObsoleteState <> TableMetadata.ObsoleteState::No then
            Description += ',' + TableMetadata.FieldCaption(ObsoleteReason) + ': ' + format(TableMetadata.ObsoleteReason);

    end;

    local procedure GetTableName(TableNo: Text): Text
    var
        AllObjWithCaption: Record AllObjWithCaption;
    begin
        AllObjWithCaption.SetFilter("Object ID", TableNo);
        AllObjWithCaption.SetRange("Object Type", AllObjWithCaption."Object Type"::Table);
        if not AllObjWithCaption.FindFirst() then
            exit('');

        exit(AllObjWithCaption."Object Name");
    end;

    var
        ExtensionManagement: Codeunit "Extension Management";
        TableFieldsNameCaption: Text;
        Table: Record "Table Metadata";
        // TableMetadate: Record memb
        tbfield: Record "Field";
        Object: Record AllObjWithCaption;
        // PageField: Record "Page Control Field";
        // PageAction: Record "Page Action";
        triggerpage: record "Page Metadata";
        TableFieldsNoTxt: Text[20];
        PageExtSourceTableTxt: Text[100];
        SourceReportTxt: Text[100];
        SourceTableTxt: Text[100];



    // cu:record co
    // InstalledApp: Record "NAV App Installed App";
}
