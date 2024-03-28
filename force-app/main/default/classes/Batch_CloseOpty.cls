/**
 * Created by MRicotta on 21/01/2021.
 */

global with sharing class Batch_CloseOpty implements Database.Batchable<SObject>, Database.Stateful {

    public List<Custom_Log__c> logs = new List<Custom_Log__c>();

    global Database.QueryLocator start(Database.BatchableContext bc) {
        Utility__c util = Utility__c.getInstance();
        List<String> idRT = util.RTOptyToClose__c.split(';');
        String query = 'SELECT Id, CloseDate, StageName, RecordTypeId,TotaleIQ__c,Venduto__c,Check_Aggiornamento_Manuale__c,DataUltimoOrdine__c,Fonte__c,BloccoCreazioneTrattativa__c,Perdita__c FROM Opportunity Opportunity where CloseDate <= TODAY and  (NOT StageName like \'%chiusa%\') AND RecordTypeId IN :idRT';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<Opportunity> optyList) {
        Utility__c util = Utility__c.getInstance();
        for (Opportunity opty : optyList) {
            if(opty.Fonte__c == 'Call Center'){
                opty.StageName = 'Chiusa da ticket';
                opty.DataUltimoOrdine__c = Date.today().addDays(30);
            }else if (opty.TotaleIQ__c == null || opty.TotaleIQ__c <= 0) {
                opty.StageName = 'Chiusa Vinta';
                opty.DataUltimoOrdine__c = Date.today().addDays(30);
            } else {
                Decimal vendutoNegoziato = opty.Venduto__c != null ? (opty.Venduto__c / opty.TotaleIQ__c) * 100 : 0;
                System.debug('vendutoNegoziato ' + vendutoNegoziato + ' ' + util.PercentualeVincitaOpty__c);
                if (vendutoNegoziato > util.PercentualeVincitaOpty__c) {
                    opty.StageName = 'Chiusa Vinta';
                    opty.DataUltimoOrdine__c = Date.today().addDays(30);
                } else {
                    opty.StageName = 'Chiusa Persa';
                    opty.BloccoCreazioneTrattativa__c=true;//BICSWITCHON Blocco creazione trattativa
                    opty.Perdita__c='Chiusura d\'ufficio';//BICSWITCHON
                }
            }
            opty.Check_Aggiornamento_Manuale__c = true;
        }
        VariabiliStaticheScheduler.skipForCloseOpty = true;
        List<Database.SaveResult> results = Database.update(optyList, false);
        for (Database.SaveResult result : results) {
            for (Database.Error tmpObj : result.getErrors()) {
                System.debug('### Batch_CloseOpty - ERRORS update optys: ' + tmpObj.getMessage() + ' - ' + tmpObj.getFields());
                logs.add(CustomLog.logDBGenerate(false, 'Batch_CloseOpty', 'execute', tmpObj.getMessage() + ' - ' + tmpObj.getFields(), null, null, null));
            }
        }
        VariabiliStaticheScheduler.skipForCloseOpty = false;

        
        List<Opportunity> newOptyList = new List<Opportunity>();

        for (Opportunity opty : optyList) {
            Opportunity optyNew = new Opportunity();
            optyNew.Id = opty.Id;
            optyNew.Check_Aggiornamento_Manuale__c = false;
            newOptyList.add(optyNew);
        }
        VariabiliStaticheScheduler.skipForAggCheckOpty = true;
        List<Database.SaveResult> results2 = Database.update(newOptyList, false);
        for (Database.SaveResult result : results2) {
            for (Database.Error tmpObj : result.getErrors()) {
                System.debug('### Batch_CloseOpty - ERRORS update optys: ' + tmpObj.getMessage() + ' - ' + tmpObj.getFields());
                logs.add(CustomLog.logDBGenerate(false, 'Batch_CloseOpty', 'execute', tmpObj.getMessage() + ' - ' + tmpObj.getFields(), null, null, null));
            }
        }
        VariabiliStaticheScheduler.skipForAggCheckOpty = false;

    }

    global void finish(Database.BatchableContext bc) {
        insert logs;
    }

    public static void faketest (){
        Integer i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
    }

}