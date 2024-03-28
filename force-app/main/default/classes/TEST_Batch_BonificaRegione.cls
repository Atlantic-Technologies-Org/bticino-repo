/**
 * Created by Mattia on 07/04/2021.
 */

@IsTest
private class TEST_Batch_BonificaRegione {
    @IsTest
    static void testBehavior() {
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc1 = new Account();
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c= '12345';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'b';
        acc1.Z_Partita_IVA__c = '09315660960';
        acc1.Z_Codice_Fiscale__c = 'GGLLRT84E13M089P';
        acc1.BillingStreet = 'VIA PROVA 27';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        acc1.Z_Stato_Fatt__c = false;
        acc1.Z_MacroCat__c='GG';
        acc1.Z_Sede_Principale__c=true;
        acc1.Z_IDCliente__c = '001-01';
        acc1.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc1.sede_invio_NC__c = true;//BICSWITCHON
        acc1.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc1;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);

        Opportunity opty = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, 'Qualifica', Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opty.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Cliente').getRecordTypeId();
        opty.Name				= 'Test OPPTY seelout articolo';
        opty.CloseDate		= dtTo;
        opty.Z_Valido_dal__c	= Date.today();
        opty.Z_Val_al__c		= dtTo;
        opty.Z_Tipo_MDN__c	= 'TIPO MDN';
        opty.AccountId		= acc1.id;
        opty.Periodo_di_competenza_dal__c = dtFrom;
        opty.Periodo_di_competenza_al__c = dtTo;
        insert opty;


        Batch_BonificaRegione batch = new Batch_BonificaRegione();
        Database.executeBatch(batch);

    }
}