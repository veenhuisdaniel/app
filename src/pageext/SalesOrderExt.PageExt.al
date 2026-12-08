pageextension 52000 "Sales Order Ext" extends "Sales Order"
{
    actions
    {

        addlast(Prompting)
        {
            action("Find Item Replacements")
            {
                ApplicationArea = All;
                Caption = 'Find Item Replacements';
                Image = Sparkle;
                ToolTip = 'Find available replacements for item lines with insufficient stock, let AI assess them, and choose whether to replace an original item.';

                trigger OnAction()
                var
                    TempReplacementContext: Record "MCON Item Repl. Result" temporary;
                    Workflow: Codeunit "MCON Item Repl. Workflow";
                    NoShortageLbl: Label 'No item lines with insufficient current inventory were found.';
                begin
                    CurrPage.SaveRecord();
                    Commit();

                    if not Workflow.GenerateReplacementProposals(Rec."No.", TempReplacementContext) then begin
                        Message(NoShortageLbl);
                        exit;
                    end;

                    TempReplacementContext.FindFirst();
                    // AI processing can start a write transaction; the modal page must open outside it.
                    Commit();
                    Page.RunModal(Page::"MCON Item Repl. Proposals", TempReplacementContext);
                    CurrPage.Update(false);
                end;
            }
        }
    }

}