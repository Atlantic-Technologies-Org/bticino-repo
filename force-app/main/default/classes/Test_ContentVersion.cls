/**
*   Author:         Ettore Scudo
*   Company:        Atlantic Technologies S.P.A. - www.atlantic-technologies.com
*   Creation Date:  22/12/2017
*   Description:    classe di test per il trigger ContentVersion e relativa classe (indirettamente copre anche CaseHandler)
*
**/
@isTest
public class Test_ContentVersion {

    static testMethod void Test_ContentVersion(){
        Test.startTest();
        
        //Creazione di content version all'interno della libreria personale
        List<ContentVersion> listCV = new List<ContentVersion>();
        for(integer i=0;i<5;i++){
            
            listCV.add(new ContentVersion(VersionData=Blob.valueOf('a'),
                                          title='name '+i+'.txt',
                                          PathOnClient='c:\name '+i+'.txt'
            ));
            
        }   
        List<Case> casi = [Select id, CaseNumber From Case order by caseNumber desc];
        if(!casi.isEmpty()){
            
            listCV[0].title = casi[0].CaseNumber + ' - previtc_' + casi[0].CaseNumber;
            listCV[0].Content_Caso__c = casi[0].Id;
            listCV[0].FirstPublishLocationId = '058D0000000PJq4';
        }
        if( !casi.isEmpty() && casi.size()>1){
            listCV[1].title = casi[1].CaseNumber + ' - previtc_' + casi[1].CaseNumber;
            listCV[1].Content_Caso__c = casi[1].Id;
            listCV[1].FirstPublishLocationId = '058D0000000PJq4';
        }
        insert listCV;
        
        Test.stopTest();
    }
    
    @testSetup
    static void generateData(){
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
       // TestMethod_Data.createIncidenze(); 
        TestMethod_Data.createCampaignCustomSetting();
        Casi__c casiCS = TestMethod_Data.createCasiCustomSetting();
        insert casiCS;
        system.debug('§§§WFCAFGUtilities.stop: '+WFCAFGUtilities.stop);
        User us = TestMethod_Data.createUserFTC();
        us.Z_Tipo_Auto__c = 'Scheda Carburante';
        system.runAs(new user(id = userInfo.getUserId())){
            insert us;
        }
        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.Z_MacroCat__c = 'EU';
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_NC__c = true;
        acc.sede_invio_extrasconto__c = true;
        acc.OwnerId = us.Id;
        insert acc;
        system.debug('§§§us.userrole: '+us.userroleId);
        system.debug('§§§us.userrole.name: '+us.userrole.name); //perchè null?
        Account acc2 = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc2.Z_MacroCat__c = 'EU';
        acc2.Z_Flag_SedeOmaggio__c = true;
        acc2.sede_invio_NC__c = true;
        acc2.sede_invio_extrasconto__c = true;
        acc2.OwnerId = us.Id;
        insert acc2;
        
        //WFCAFGUtilities
        WFCAFGUtilities.setStop(false);
        VariabiliStatiche.runFatturazioneCC = true;
        //Edit EScudo, 21/12/17: Creazione ticket
        Case ticket = TestMethod_Data.createCase();
        Case ticketFTC = TestMethod_Data.createCase();
        List<Case> casiList = new List<Case>();
        Contact cont = TestMethod_Data.createContact();
        if(acc.Id != null){
            insert cont;
            ticket.AccountId = acc.Id;
            ticket.Z_Valorizzazione__c = 500000;
            ticket.Status = 'Chiuso';
            ticket.Z_Caso_Servizio__c = cost.ServPrevMH;
            casiList.add(ticket);
        }
        ticketFTC = ticket.clone();
        ticketFTC.Z_Caso_Servizio__c = Cost.ServPrevVideo;
        ticketFTC.Z_Caso_Oggetto__c = Cost.OggPrevTVCC;
        casiList.add(ticketFTC);
        insert casiList;
        VariabiliStatiche.runFatturazioneCC = false;
        utility__c ut = TestMethod_Data.createUtilityCS();
        ut.Regex_matcher_Preventivo_Content__c = '[0-9]{8} - (p|P)(r|R)(e|E)(v|V)[a-zA-Z]{3}_[0-9]{8}';
        insert ut;

    }
}