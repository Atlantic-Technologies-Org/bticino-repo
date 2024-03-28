/**
 * Created by Mattia on 17/05/2021.
 */

@IsTest
private class TEST_OppTerrAssignDefaultLogicFilter {
    public static testmethod void oppTerrAssigntest(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;
        accgg.Z_Stato_Fatt__c = true;
        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'MIlano';
        accgg.Z_Provincia_sede_legale__c = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;

        List<id> opplistid=new List<id>();
        User us = [SELECT Id FROM User WHERE Name = 'ANTONIO LO COCO'];
        System.runAs(us){
            Opportunity opp = new Opportunity();
            opp.Name = 'Test';
            opp.AccountId=accgg.Id;
            opp.DaAssegnare__c=true;
            opp.StageName='Qualifica';
            opp.CloseDate= date.today().addDays(1);
            opp.Stato__c = 'Vendita';
            insert opp;
            opplistid.add(opp.id);
        }





        //main class
        OppTerrAssignDefaultLogicFilter oppcheck=new OppTerrAssignDefaultLogicFilter();


        Map<Id,Id> mapid=oppcheck.getOpportunityTerritory2Assignments(opplistid);
        Id activeModel = oppcheck.ActiveModelId;

        OppTerrAssignDefaultLogicFilter.Territory2Priority innerclass=new OppTerrAssignDefaultLogicFilter.Territory2Priority(null,1234,true);
        System.debug(innerclass.territory2Id);
        System.debug(innerclass.priority);
        System.debug(innerclass.moreTerritoriesAtPriority);

    }

}