// Daniele Tecci 22/11/2016

@isTest
public class Test_IscrizioneCorsi {
	static testMethod void test_getContactInfo() {
        
        //Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();
		
		system.runAs(us){
		
			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    Z_CAP__c cap = TestMethod_Data.createCAP();
		    insert cap;
		    
		    Z_Nazione__c nazione = TestMethod_data.createNazione();
		    insert nazione;
		    
		    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		    insert codOgg;
		    
		    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		    insert codServCS;
		    
		    //Creazione custom setting per escludere campagna privacy contatto
		    TestMethod_Data.createCampaignCustomSetting();
		}
        
        //Creazione cliente
        Account accInst = TestMethod_Data.createAccount();
        /*accInst.Z_MacroCat__c = Cost.MacroCAT_IQ;
        accInst.name= 'inst';*/
        insert accInst;
        
        //Recupero campi Codice Servizi e Macro Cat dell'account
		accInst = [select id, Z_Codice_Servizi__c,Z_MacroCat__c from Account where id=:accInst.Id];
		WFCAFGUtilities.stop = false;
        
        //Creazione referente
        Contact conInst = new Contact(AccountId=accInst.Id, Z_Nominativo_Principale__c=false,
									Email='same@email.it', firstName='firstName',
									lastName='lastName', 
									Z_Codice_Servizi_Contatto__c=accInst.Z_Codice_Servizi__c,
									Z_MacroCat__c = accInst.Z_MacroCat__c);
        insert conInst;
        IscrizioneCorsi.getContactInfo(conInst.Id);
        IscrizioneCorsi.getCampaigns('',conInst.Id,'Contact');
        IscrizioneCorsi.getCampaigns('test',conInst.Id,'Contact');
    }
    
    static testMethod void test_getLeadInfo() {
        
        //Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();
		
		system.runAs(us){
		
			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    Z_CAP__c cap = TestMethod_Data.createCAP();
		    insert cap;
		    
		    Z_Nazione__c nazione = TestMethod_data.createNazione();
		    insert nazione;
		    
		    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		    insert codOgg;
		    
		    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		    insert codServCS;
		    
		    //Creazione custom setting per escludere campagna privacy contatto
		    TestMethod_Data.createCampaignCustomSetting();
		}
        
        //Creazione Lead
        Lead lead = TestMethod_Data.creaLead();
        lead.Status = 'Aperto';
        lead.Z_Macrocategoria__c = 'CFI';
        lead.Email = 'test@test.it';
        lead.Z_Email__c = 'test@test.it';
        insert lead;
        
        IscrizioneCorsi.getLeadInfo(lead.Id);
        IscrizioneCorsi.getCampaigns('',lead.Id,'Lead');
        IscrizioneCorsi.getCampaigns('test',lead.Id,'Lead');
    }
    
	static testMethod void test_getCampaigns() {
            
         /* Test CLASSI:
          * SelezioneCorsi
          */
        
        // Creo un cliente installatore
        
        //Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();
		
		system.runAs(us){
		
			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    Z_CAP__c cap = TestMethod_Data.createCAP();
		    insert cap;
		    
		    Z_Nazione__c nazione = TestMethod_data.createNazione();
		    insert nazione;
		    
		    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		    insert codOgg;
		    
		    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		    insert codServCS;
		    
		    //Creazione custom setting per escludere campagna privacy contatto
		    TestMethod_Data.createCampaignCustomSetting();
		}
        
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for CORSI';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;
        
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1122334455';
        acc.Z_Codice_Fiscale__c = '1122334455';
        acc.BillingStreet = 'VIA test1';
        acc.Z_Region__c = 'R02';
        insert acc;
        insert TestMethod_Data.createQualificaContatto('ALTRO');
        Contact nom 		= TestMethod_Data.createNom(acc);
        nom.Email 			= 'x.y@z.it';
        //29/02/2016:ABorsani:gestione macrocategoria 2016
        nom.Z_Macrocat__c 	= acc.Z_Macrocat__c;
        insert nom;

        // Inserisco un corso
        Campaign corso = new Campaign();
        corso.Name = 'PROVA';
        corso.Status = Cost.STATO_INVITATO;
        corso.StartDate = date.Today() + 30;
        corso.Type = Cost.TIPO_CAMPAGNE;
        corso.Z_CF_Localita__c = 'MILANO';
        corso.Z_CF_MaxPart__c = 100;
        corso.Z_CF_Selezionato__c = true;
        VariabiliStatiche.runInserimentoStatiMembri = false;
            insert corso;
        VariabiliStatiche.runInserimentoStatiMembri = true;
        
        //Creazione Lead
        Lead lead = TestMethod_Data.creaLead();
        lead.Status = 'Aperto';
        lead.Z_Macrocategoria__c = 'CFI';
        lead.Email = 'test@test.it';
        lead.Z_Email__c = 'test@test.it';
        insert lead;
        
        List<CampaignMember> lcm = new List<CampaignMember>();
        lcm = [Select Id, ContactId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember 
                                    Where ContactId = :nom.Id and CampaignId = :corso.Id];
        if(!lcm.isEmpty()) {
            for(CampaignMember cm : lcm) {
                cm.Status = Cost.STATO_INVITATO;
                update cm;
            }
        } else {
            CampaignMember cm = new CampaignMember();
            cm.CampaignId = corso.Id;
            cm.ContactId = nom.Id;
            cm.Status = Cost.STATO_INVITATO;
            cm.Z_Presenza_a_pranzo__c = true;
            VariabiliStatiche.runClonazioneProgetto = false;
            insert cm;
        }
        IscrizioneCorsi.getCampaigns('',nom.Id,'Contact');
        IscrizioneCorsi.getCampaigns('test',nom.Id,'Contact');
        System.debug(': ' + JSON.serialize(corso));
        //String cCorso = '{"selezionato":false,"pranzo":true,"invitato":false,"corso":{"attributes":{"type":"Campaign","url":"/services/data/v38.0/sobjects/Campaign/7018E0000004FFDQA2"},"Z_CF_Selezionato__c":true,"Z_CF_MaxPart__c":100,"Z_CF_Localita__c":"MILANO","Name":"PROVA","StartDate":"2016-12-11","NumberOfContacts":1,"Z_CF_Posti_Disponibili__c":100,"Type":"Corso di Formazione","Z_CF_Chiusura_Forzata__c":false,"Id":"7018E0000004FFDQA2"}}';
        String cCorso = '{"selezionato":false,"pranzo":true,"invitato":false,"corso":' + JSON.serialize(corso) +'}';
        IscrizioneCorsi.saveInv(cCorso, nom.Id,'Contact',null,null);
        
        IscrizioneCorsi.saveInv(cCorso,lead.Id,'Lead','dtecci@atlantic.it','637218');
        lead.Email = '';
        update lead;
        IscrizioneCorsi.saveInv(cCorso,lead.Id,'Lead',null,null);
        
        cCorso = '{"selezionato":false,"pranzo":true,"invitato":true,"corso":{"attributes":{"type":"Campaign","url":"/services/data/v38.0/sobjects/Campaign/7018E0000004FFDQA2"},"Z_CF_Selezionato__c":true,"Z_CF_MaxPart__c":100,"Z_CF_Localita__c":"MILANO","Name":"PROVA","StartDate":"2016-12-11","NumberOfContacts":1,"Z_CF_Posti_Disponibili__c":100,"Type":"Corso di Formazione","Z_CF_Chiusura_Forzata__c":false,"Id":"7018E0000004FFDQA2"}}';
        IscrizioneCorsi.saveInv(cCorso, nom.Id,'Contact',null,null);
        cCorso = '{"selezionato":true,"pranzo":true,"invitato":false,"corso":{"attributes":{"type":"Campaign","url":"/services/data/v38.0/sobjects/Campaign/7018E0000004FFDQA2"},"Z_CF_Selezionato__c":true,"Z_CF_MaxPart__c":100,"Z_CF_Localita__c":"MILANO","Name":"PROVA","StartDate":"2016-12-11","NumberOfContacts":1,"Z_CF_Posti_Disponibili__c":100,"Type":"Corso di Formazione","Z_CF_Chiusura_Forzata__c":false,"Id":"7018E0000004FFDQA2"}}';
        IscrizioneCorsi.saveInv(cCorso, nom.Id,'Contact','dtecci@atlantic.it','76218');
   
        VariabiliStatiche.runClonazioneProgetto = true;
        
    }
}