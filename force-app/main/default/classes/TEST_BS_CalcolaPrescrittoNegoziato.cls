/**
 * @File Name          : Test_BS_CalcolaPrescrittoNegoziato.cls
 * @Description        : 
 * @Author             : eclemente
 * @Group              : 
 * @Last Modified By   : eclemente
 * @Last Modified On   : 2019-5-23 12:37:57
 * @Modification Log   : 
 *==============================================================================
 * Ver         Date                     Author                    Modification
 *==============================================================================
 * 1.0    2019-5-23 11:59:17   eclemente     Initial Version
**/
@IsTest
public class TEST_BS_CalcolaPrescrittoNegoziato 
{
    @TestSetup
    static void csCreator(){
        VariabiliStatiche.skipForNegoziazione = true;
        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;
        Utility__c cs2 = new Utility__c(StageName4NegoziatoPrescritto__c = 'Chiusa da ticket,Chiusa Vinta,Chiusa Persa,Chiusa,Qualifica,Preventivazione,Negoziazione');
        insert cs2;
    }
    @IsTest
    static void getOpty(){
        VariabiliStatiche.skipForNegoziazione = true;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;        

        
        Z_Progetto__c p1 = new Z_Progetto__c();
        p1.Z_Account__c = acc.Id;

        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.Tipologia__c = 'Mercato';
        opp.Fonte__c = 'Mercato';
        //opp.StageName='Negoziazione';
        opp.StageName = 'Qualifica';
        opp.Stato__c = 'Vendita';
        opp.CloseDate= Date.today().addYears(1);
        opp.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Lavoro').getRecordTypeId();
        insert opp;

        
        p1.Opportunity__c = opp.Id;
        insert p1;
        
        String optyType = opp.Tipologia__c;
        System.debug('optyType : '+optyType);
        

        

        Test.startTest();
        BS_CalcolaPrescrittoNegoziato.getProj(p1.Id);
        BS_CalcolaPrescrittoNegoziato.getOpty(opp.Tipologia__c,p1.Id);
        String stageNameOpty  = Utility__c.getinstance().StageName4NegoziatoPrescritto__c;
        System.debug('Utility__c.getinstance().StageName4NegoziatoPrescritto__c : '+Utility__c.getinstance().StageName4NegoziatoPrescritto__c);

        Test.stopTest();
        
    }
    @IsTest
    static void calcolaPrescrittoNegoziato(){
        VariabiliStatiche.skipForNegoziazione = true;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;


        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.Tipologia__c = 'Mercato';
        opp.Fonte__c = 'Mercato';
        //opp.StageName='Negoziazione';
        opp.StageName = 'Qualifica';
        opp.Stato__c = 'Vendita';
        opp.CloseDate= Date.today().addYears(1);
        opp.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Lavoro').getRecordTypeId();
        insert opp;

        Opportunity opp2 = new Opportunity();
        opp2.Name = 'Test';
        opp2.AccountId=acc.Id;
        opp2.DaAssegnare__c=true;
        opp2.Tipologia__c = 'Prescrizione';
        opp2.Fonte__c = 'Prescrizione';
        //opp.StageName='Negoziazione';
        opp2.StageName = 'Qualifica';
        opp2.Stato__c = 'Prescrizione';
        opp2.CloseDate= Date.today().addYears(1);
        opp2.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Prescrizione').getRecordTypeId();
        insert opp2;

        String optyType = 'Lavoro';
        String optyType2 = 'Prescrizione';
        System.debug('optyType : '+optyType);

        Z_Progetto__c p1 = new Z_Progetto__c();
        p1.Opportunity__c = opp.Id;
        p1.Z_Account__c = acc.Id;
        insert p1;

        Potenziale__c pot = new Potenziale__c();
        pot.Progetto__c = p1.Id;
        pot.Attivo__c = true;
        insert pot;

        Product2 prod = new Product2(
            Name = 'Product X',
            ProductCode = 'Pro-X',
            IsActive = true
        );
        insert prod;

        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp2.Id,
            Quantity = 5,
            PricebookEntryId = [SELECT Id FROM PricebookEntry LIMIT 1][0].Id,
            TotalPrice = 120
        );
        insert oli;
        
        List<Opportunity> optyList = [SELECT Id, Aggiornata__c FROM Opportunity];
        System.debug('optyList : '+optyList);
        List<Opportunity> selectedOptyList = [SELECT Id, Aggiornata__c FROM Opportunity WHERE Id =:opp.Id ];
        System.debug('selectedOptyList : '+selectedOptyList);
        
        Test.startTest();
        
        BS_CalcolaPrescrittoNegoziato.calcolaPrescrittoNegoziato(p1.Id, optyType, selectedOptyList, optyList);
        
        BS_CalcolaPrescrittoNegoziato.calcolaPrescrittoNegoziato(p1.Id, optyType2, selectedOptyList, optyList);
        
        BS_CalcolaPrescrittoNegoziato.checkPermissionOnProject(p1.Id);
        
        List<OpportunityLineItem> oppLineItem = [SELECT Id FROM OpportunityLineItem WHERE OpportunityId =:selectedOptyList];
        
        Test.stopTest();
    }
}