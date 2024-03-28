@isTest
private class Test_ToolsUtilities {
static testMethod void myUnitTest() {
String st = '_';



String[] arrSt= new String[]{ 'ciao', 'pippo' };

//ToolsUtilities.getTriggers();
ToolsUtilities.debugOwnTriggers(st);
ToolsUtilities.debugOwnTriggers();
ToolsUtilities.getPickListValue(Account.Industry.getDescribe()); 
ToolsUtilities.debugPickListValue(Account.Industry.getDescribe());
ToolsUtilities.debugPickListValue(Account.Industry.getDescribe(), st);
ToolsUtilities.debugArray( arrSt);
//ToolsUtilities.debugArray( arrObj );
ToolsUtilities.debugArray( arrSt, st );
//ToolsUtilities.debugArray( arrObj, st );

        }
}