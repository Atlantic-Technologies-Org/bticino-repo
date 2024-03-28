/**
 * Created by MRicotta on 17/05/2021.
 */

@IsTest
private class TEST_Util_Opportunity {
    @IsTest
    static void testBehavior() {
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
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        acc.Z_Stato_Cliente__c = 'Attivo';
        insert acc;


        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Gara';
        opp.Z_GGRiferimento__c = acc.Id;

        insert opp;

        List<OpportunityTeamMember> salesTeam = new List<OpportunityTeamMember>();
        System.debug(acc.OwnerId);
        salesTeam.add(Util_OppTeamMember.createOTM(acc.OwnerId, opp.Id, Util_OppTeamMember.TITOLARE_CLIENTE, Util.Permission.READ.Name()));
        Map<String, List<Opportunity>> mapOpty = new Map<String, List<Opportunity>>();
        mapOpty.put(acc.BillingState, new List<Opportunity>{opp});
        Util_Opportunity.checkUserByTerritory(salesTeam, mapOpty);
        Util_Opportunity.getMdnMap(null,new Set<String>()); 
    }
}