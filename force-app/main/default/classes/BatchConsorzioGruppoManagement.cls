/**
 * Created by mmarinelli on 25/05/2022.
 * TestClass: SchedConsorzioGruppoManagementTest
 */

global class BatchConsorzioGruppoManagement implements Database.Batchable<SObject>{
    global Database.QueryLocator start(Database.BatchableContext BC){
        Date dToday = Date.today();
        String query = 'SELECT Id,Z_Flag_Consorzio__c,Z_Flag_Gruppo__c,Z_Gruppo__c,Z_Consorzio__c,' +
                'ConsorzioGruppoActionDate__c,ConsorzioGruppoActionUser__c,Flag_ConsorzioNew__c,' +
                'Flag_GruppoNew__c,ConsorzioNew__c,GruppoNew__c,' +
                'Data_newFlagConsorzio__c,Data_newFlagGruppo__c,Data_NewConsorzio__c,Data_NewGruppo__c ' +
                'FROM Account ' +
                'WHERE (Data_newFlagConsorzio__c =: dToday OR Data_newFlagGruppo__c =: dToday OR Data_NewConsorzio__c =: dToday OR Data_NewGruppo__c =: dToday)';
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext bc, List<Account> records){
        Date dTodayExecute = Date.today();
        for(Account myAcc : records) {
            if(myAcc.Data_newFlagConsorzio__c == dTodayExecute){myAcc.Z_Flag_Consorzio__c = myAcc.Flag_ConsorzioNew__c;myAcc.Flag_ConsorzioNew__c = false;myAcc.Data_newFlagConsorzio__c = null;}
            if(myAcc.Data_newFlagGruppo__c == dTodayExecute){myAcc.Z_Flag_Gruppo__c = myAcc.Flag_GruppoNew__c;myAcc.Flag_GruppoNew__c = false;myAcc.Data_newFlagGruppo__c = null;}
            if(myAcc.Data_NewConsorzio__c == dTodayExecute){myAcc.Z_Consorzio__c = myAcc.ConsorzioNew__c;myAcc.ConsorzioNew__c = null;myAcc.Data_NewConsorzio__c = null;}
            if(myAcc.Data_NewGruppo__c == dTodayExecute){myAcc.Z_Gruppo__c = myAcc.GruppoNew__c;myAcc.GruppoNew__c = null;myAcc.Data_NewGruppo__c = null;}
            myAcc.ConsorzioGruppoActionDate__c = null;
            myAcc.ConsorzioGruppoActionUser__c = null;
        }
        update records;
    }
    global void finish(Database.BatchableContext bc){}
}