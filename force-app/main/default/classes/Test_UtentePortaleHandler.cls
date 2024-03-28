/**
 * Created by lsenesi on 10/10/2019.
 */

@IsTest
private class Test_UtentePortaleHandler {
    
    static testMethod void testBehavior() {
        List<Z_PortalUser__c> portalUsers = [SELECT Id, Z_isEnabled__c, Z_Contatto__c, Z_Login__c FROM Z_PortalUser__c WHERE Z_Login__c = 'iamnew2121@atlantic.it' LIMIT 1];
        Z_PortalUser__c tmpUser = portalUsers.get(0);
        tmpUser.Z_isEnabled__c = false;
        update tmpUser;
    }

    @TestSetup
    static void generateData(){
        TestMethod_Data.createCampaignCustomSetting();

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '15645';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'accgg';
        acc.Z_Partita_IVA__c = '00145541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'MILANO';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'MI';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'MIlano';
        acc.Z_Provincia_sede_legale__c = 'MI';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Stato_Fatt__c = false;
        acc.Z_MacroCat__c='GG';
        acc.Z_Sede_Principale__c=true;
        acc.Z_IDCliente__c = '001-23';
        insert acc;

        Z_Portale__c portale = new Z_Portale__c();
        portale.Z_URL__c = 'http://thisisatest';
        portale.Z_Attivo__c = true;
        portale.Z_Giorni_Validita_Password__c = 4;
        portale.Z_Liberatoria__c = 'Y';
        portale.Z_Area_di_competenza__c = 'WEB - Portale Web';
        portale.Z_Macrocategoria__c = 'CFI;CAT';
        portale.Z_DescrPortale__c = 'Portale di test';
        portale.Z_Predefinito__c = true;
        portale.Z_Regolamento_Obbligatorio__c = true;
        portale.Z_Newsletter__c = true;
        portale.Z_URL_Principale__c = true;
        insert portale;

        Z_PortalUser__c aduser = new Z_PortalUser__c();
        aduser.Z_isEnabled__c = true;
        aduser.Z_isAddressDoctor__c = true;
        aduser.Z_Login__c = '1343444';
        aduser.Z_Password__c = 'testuser';
        aduser.Name = 'Address Doctor';
        aduser.Z_Inattivo_x_decorrenza__c = false;
        insert aduser;

        Contact c1 = TestMethod_Data.createContact();
        c1.AccountId = acc.Id;
        c1.FirstName = 'Nora1';
        c1.LastName = 'Zoe1';
        c1.Email = 'iamnew2121@atlantic.it1';
        c1.Z_FirstNameNorm__c = Normalization.NormalizeName('Nora1');
        c1.Z_LastNameNorm__c = Normalization.NormalizeName('Zoe1');
        c1.Z_NewsletterTMP__c = portale.Id + ';';
        c1.Z_MacroCat__c = acc.Z_MacroCat__c;
        insert c1;

        Lead lea = TestMethod_Data.creaLead();
        lea.Z_Area__c='M2';
        insert lea;

        Z_PortalUser__c puser = new Z_PortalUser__c();
        puser.Z_isEnabled__c = true;
        puser.Z_isAddressDoctor__c = false;
        puser.Z_Login__c = 'iamnew2121@atlantic.it';
        puser.Z_Password__c = 'Qwerty123';
        puser.Name = 'Lead Portal User';
        puser.Z_Inattivo_x_decorrenza__c = false;
        puser.Z_Contatto__c = c1.Id;
        puser.Z_Lead__c = lea.Id;
        insert puser;
    }
}