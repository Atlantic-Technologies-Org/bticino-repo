/**
 * Created by slantini on 4/27/2021.
 */
@isTest
public with sharing class Test_Gestione_Parco_New_2 {
    
    static final String CLASS_NAME = Test_Gestione_Parco_New_2.class.getName();
    
    static testMethod void testGestioneParcoUtenti_001(){

        Test.startTest();

        User u = [select id, userRoleId from User where userRole.Name like '%KAU%' limit 1];
        System.RunAs(u){
            PageReference pr = Page.gestioneParcoUtenti;
            Test.setCurrentPage(pr);
            gestioneParcoUtenti gpu = new gestioneParcoUtenti();
            //27/06/18, EScudo: Changed Region with Area
            //gpu.selectedRegion = 'R01';
            gpu.selectedRegion = 'M1';
            gpu.isNotFTC = FALSE;
            gpu.pageVerifiche();
            gpu.pageBackVerifiche();
        }

        User u1 = [select id, userRoleId from User where userRole.Name like '%KAU%' limit 1];
        System.RunAs(u1){
            PageReference pr = Page.gestioneParcoUtenti;
            Test.setCurrentPage(pr);
            gestioneParcoUtenti gpu = new gestioneParcoUtenti();
            //27/06/18, EScudo: Changed Region with Area
            //gpu.selectedRegion = 'R01';
            gpu.selectedRegion = 'M1';
            gpu.isNotFTC = TRUE;
            gpu.pageRegion_FTC();
            gpu.pageBackRegFTC();
            gpu.isNotFTC = FALSE;
            gpu.pageRegion_FTC();
            gpu.pageBackRegFTC();
        }

        User u2 = [select id, userRoleId from User where userRole.Name like '%KAU%' limit 1];
        System.RunAs(u2){
            PageReference pr = Page.gestioneParcoUtenti;
            Test.setCurrentPage(pr);
            gestioneParcoUtenti gpu = new gestioneParcoUtenti();
            //27/06/18, EScudo: Changed Region with Area
            //gpu.selectedRegion = 'R01';
            gpu.selectedRegion = 'M1';
            gpu.isNotFTC = TRUE;
            gpu.pageFTC_Region();
            gpu.pageBackFTCReg();
    //        gpu.isNotFTC = FALSE;
//            gpu.pageFTC_Region();
  //          gpu.pageBackFTCReg();
        }

        Test.stopTest();
    }
    
    static testMethod void testGestioneParcoUtenti_001_bis(){

        Test.startTest();

        User u3 = [select id, userRoleId from User where userRole.Name like '%KAU%' limit 1];
        System.RunAs(u3){
            PageReference pr = Page.gestioneParcoUtenti;
            Test.setCurrentPage(pr);
            gestioneParcoUtenti gpu = new gestioneParcoUtenti();
            //27/06/18, EScudo: Changed Region with Area
            //gpu.selectedRegion = 'R01';
            gpu.selectedRegion = 'M1';
            gpu.isNotFTC = TRUE;
            gpu.pageFTC_FTC();
            gpu.pageBackFTCFTC();
            gpu.isNotFTC = FALSE;
            gpu.pageFTC_FTC();
            gpu.pageBackFTCFTC();
        }

        User u4 = [select id, userRoleId from User where userRole.Name like '%KAM%' and isActive = true limit 1];
        System.RunAs(u4){
            PageReference pr = Page.gestioneParcoUtenti;
            Test.setCurrentPage(pr);
            gestioneParcoUtenti gpu = new gestioneParcoUtenti();
            //27/06/18, EScudo: Changed Region with Area
            //gpu.selectedRegion = 'R01';
            gpu.selectedRegion = 'M1';
            gpu.isNotFTC = TRUE;
            gpu.pageDimissionario();
            gpu.pageBackDim();
            gpu.isNotFTC = FALSE;
            //gpu.pageDimissionario();
            gpu.pageBackDim();
        }

        Test.stopTest();
    }
    
    // Copro alcune righe entrando come utente DIY
    static testMethod void testGestioneParcoUtenti_002(){

        // Riga 531 - entro come utente DIY
        User u = [select id from User where alias='REG_DIY'];
        System.RunAs(u){
            PageReference pr = Page.gestioneParcoUtenti;
            Test.setCurrentPage(pr);
            gestioneParcoUtenti gpu = new gestioneParcoUtenti();
            gpu.getElencoRegion();
        }

    }

    // Copro alcune righe entrando come utente FTC
    static testMethod void testGestioneParcoUtenti_003(){

        User u = [select id from User where alias='ADOMAS'];
        System.RunAs(u){
            PageReference pr = Page.gestioneParcoUtenti;
            Test.setCurrentPage(pr);
            gestioneParcoUtenti gpu = new gestioneParcoUtenti();
            gpu.getElencoRegion();
        }
    }

    // Gestisco il caso REG >>> FTC
    static testMethod void testGestioneParcoUtenti_004(){

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();

        // Imposto le condizioni per il caso REGION>>FTC
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.ragSociale = '';
        gpu.macrocategoria = 'IQ';
        gpu.prov = 'SV';
        gpu.selectedFtc = '107-MASSIMO ADORNO';
        gpu.selectedFTCDest = '104-ALESSANDRO AGLIATI';
        gpu.pageRegion_FTC = '/apex/cambioParcoRegionFTC';
        gpu.isNotFTC = true;
        gpu.pageRegion_FTC();
        gpu.isNotFTC = false;
        gpu.pageRegion_FTC();

        // Cerco i clienti
        PageReference prREG_FTC = Page.cambioParcoRegionFtc;
        Test.setCurrentPage(prREG_FTC);
        Test.StartTest();
        gpu.find();
        gpu.seleziona();
        gpu.sposta();
        Account acc = [select Id, OwnerId
        				From Account
        				/*Where IsDeleted = false and Z_Stato_Cliente__c = 'Attivo' and
                                //27/06/18, EScudo: Changed Z_Region__c with Z_MacroArea__c
        						//Z_Region__c = '01' and Z_Macrocategoria__c = 'IQ' and
                                Z_MacroArea__c = 'M1' and Z_Macrocategoria__c = 'IQ' and
        						BillingState = 'SV' and Owner.isActive = true
        				*/
        				limit 1];
        gpu.SetId.add(acc.Id);
        gpu.customClientiSelezionati = New List<gestioneParcoUtenti.CustomAccount>();
        gpu.customClientiSelezionati.add(New gestioneParcoUtenti.CustomAccount(true,acc,'Attivo'));

        // Inserisco un PRG ideale avente titolare l'FTC Destinatario
        Z_Progetto__c prg = TestMethod_Data.createProgetto();

        // Aggiungo a quel progetto il cliente coinvolto di cui sopra per far scattare l'execute del batch sui clienti coinvolti
        TestMethod_Data.createClienteCoinvoltoAcc(prg,acc);

        // Salvo
        
        gpu.salvaDaRegionAFtc();
        gpu.SetId.clear();
        gpu.salvaDaRegionAFtc();

        // Esco
        gpu.pageBackRegFTC();
        Test.StopTest();

    }

    // Gestisco il caso FTC >>> REG
    static testMethod void testGestioneParcoUtenti_005(){

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();

        // Imposto le condizioni per il caso FTC>>REGION
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.ragSociale = '';
        gpu.macrocategoria = 'IQ';
        gpu.prov = 'SV';
        gpu.selectedFtc = '107-MASSIMO ADORNO';
        gpu.selectedFTCDest = '104-ALESSANDRO AGLIATI';
        gpu.pageFTC_Region = '/apex/cambioParcoFTCRegion';
        gpu.isNotFTC = true;
        gpu.pageFTC_Region();
        gpu.isNotFTC = false;
        gpu.pageFTC_Region();

        // Cerco i clienti e li sposto
        PageReference prFTC_REG = Page.cambioParcoFtcRegion;
        Test.setCurrentPage(prFTC_REG);

        // Riga 1169 - Salvo con errore perché non ci sono clienti selezionati
        //gpu.salvaDaFtcARegion();
        Test.StartTest();
        gpu.find();
        gpu.seleziona();
        gpu.sposta();

        //String IDftcOrig = [select Id from user where Z_Cod_FTC_RM__c = '107'].Id;
        String IDftcOrig = UserInfo.getUserId();
        Account acc2 = [select Id, OwnerId From Account
                        /*Where IsDeleted = false and Z_Stato_Cliente__c = 'Attivo'
                        //27/06/18, EScudo: Changed Z_Region__c with Z_MacroArea__c
                        //and Z_Region__c = '01' and Z_Macrocategoria__c = 'IQ'
                        and Z_MacroArea__c = 'M1' and Z_Macrocategoria__c = 'IQ'
                        and OwnerId = :IDftcOrig
                        */
                        limit 1];

        gpu.SetId.add(acc2.Id);
        gpu.customClientiSelezionati = New List<gestioneParcoUtenti.CustomAccount>();
        gpu.customClientiSelezionati.add(New gestioneParcoUtenti.CustomAccount(true,acc2,'Attivo'));

        // Inserisco un PRG ideale
        Z_Progetto__c prg = TestMethod_Data.createProgetto();

        // Aggiungo a quel progetto il cliente coinvolto di cui sopra per far scattare l'execute del batch sui clienti coinvolti
        TestMethod_Data.createClienteCoinvoltoAcc(prg,acc2);

        // Salvo

        gpu.salvaDaFtcARegion();
        gpu.SetId.Clear();
        Test.StopTest();
        gpu.salvaDaFtcARegion();
        gpu.pageBackFTCReg();

    }

    // Gestisco il caso FTC >>> FTC
    static testMethod void testGestioneParcoUtenti_006(){

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();

        // Imposto le condizioni per il caso FTC>>FTC
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.ragSociale = 'ele';
        gpu.macrocategoria = 'IQ';
        gpu.prov = 'SV';
        gpu.selectedFtc = '107-MASSIMO ADORNO';
        gpu.selectedFTCDest = '104-ALESSANDRO AGLIATI';
        gpu.pageFTC_FTC = '/apex/cambioParcoFTCFTC';
        gpu.pageFTC_FTC();
        gpu.isNotFTC = false;
        gpu.pageFTC_FTC();
        Test.startTest();
        // Cerco i clienti e li sposto
        PageReference prFTC_FTC = Page.cambioParcoFtcFtc;
        Test.setCurrentPage(prFTC_FTC);
        //gpu.find();
        gpu.SearchAcc();
        gpu.deseleziona();
        gpu.seleziona();
        gpu.sposta();
        
        // Imposto come selezionato un cliente del ftc sorgente
        //String IDftcOrig = [select Id from user where Z_Cod_FTC_RM__c = '107'].Id;
        String IDftcOrig = UserInfo.getUserId();
        Account acc3 = [select Id, OwnerId From Account
                        /*Where IsDeleted = false and Z_Stato_Cliente__c = 'Attivo'
                        //27/06/18, EScudo: Changed Z_Region__c with Z_MacroArea__c
                        //and Z_Region__c = '01' and Z_Macrocategoria__c = 'IQ'
                        and Z_MacroArea__c = 'M1' and Z_Macrocategoria__c = 'IQ'
                        and OwnerId = :IDftcOrig
                        */
                        limit 1];
        gpu.SetId.add(acc3.Id);
        gpu.customClientiSelezionati = New List<gestioneParcoUtenti.CustomAccount>();
        gpu.customClientiSelezionati.add(New gestioneParcoUtenti.CustomAccount(true,acc3,'Attivo'));

        // Inserisco un PRG ideale (che non avrà T.Az e CC perché non funzionanao i trigger)
        Z_Progetto__c prg = TestMethod_Data.createProgetto();

        // Aggiungo a quel progetto il cliente coinvolto di cui sopra per far scattare l'execute del batch sui clienti coinvolti
        TestMethod_Data.createClienteCoinvoltoAcc(prg,acc3);

        // Salvo

        gpu.salvaDaFtcAFtc();
        gpu.SetId.Clear();
        gpu.salvaDaFtcAFtc();
        gpu.pageBackFTCFTC();
        Test.stopTest();

    }


    // Gestisco il caso VARIFICHE
    static testMethod void testGestioneParcoUtenti_007(){

        Test.startTest();

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();

        // Imposto le condizioni per il caso VERIFICHE
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.selectedFtc = '107-MASSIMO ADORNO';
        gpu.selectedFTCDest = '104-ALESSANDRO AGLIATI';
        gpu.pageVerificaTitolare = '/apex/verificaTitolare';
        PageReference prVERIF = Page.verificaTitolare;
        Test.setCurrentPage(prVERIF);
        gpu.isNotFTC = true;
        gpu.pageVerifiche();
        gpu.isNotFTC = false;
        gpu.pageVerifiche();
        gpu.calcPresenzeInOggettiVerifiche();
        gpu.exportVerifiche();

        gpu.findCliVerifiche();
        gpu.findCliTeamVerifiche();
        gpu.findTrattVerifiche();
        gpu.findTrattChiuseVerifiche();
        gpu.findTrattTeamVendVerifiche();
        gpu.findPrgVerifiche();
        gpu.findPrgCoinvTeamVerifiche();
        gpu.pageBackVerifiche();

        Test.stopTest();
    }

    // Gestisco il caso DIMISSIONARIO
    static testMethod void testGestioneParcoUtenti_008(){

		Test.startTest();

		// Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();

        // Imposto le condizioni per il caso DIMISSIONARIO
        gpu.pageDimissionario = '/apex/cambioTitolaritaDimissionario';
        PageReference prDIM = Page.cambioTitolaritaDimissionario;
        Test.setCurrentPage(prDIM);

        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.isNotFTC = true;
        gpu.pageDimissionario();
        gpu.isNotFTC = false;
        gpu.pageDimissionario();

        gpu.selectedFTCDim = '107-MASSIMO ADORNO';
        gpu.selectedFTC = '104-ALESSANDRO AGLIATI';

        gpu.findTratt();
        gpu.cliTrattCh = 'ELE';

        gpu.annoDal = '-';
        gpu.annoAl = '2009';
        gpu.findNewTrattCh();
        gpu.findNewTrattative();

        gpu.annoDal = '2011';
        gpu.annoAl = '-';
        gpu.findNewTrattCh();
        gpu.findNewTrattative();


        gpu.annoDal = '2011';
        gpu.annoAl = '2009';
        gpu.findNewTrattCh();
        gpu.findNewTrattative();


        gpu.annoDal = '2009';
        gpu.annoAl = '2011';
        gpu.findNewTrattative();
        gpu.findNewTrattCh();

        gpu.findTrattCh();
        gpu.findPrg();
        gpu.findClCoinv();
        gpu.findTeamAz();

        gpu.selectedFTCDim = gpu.selectedFTC;
        gpu.pageTeamVendite();
        gpu.pageTeamClienti();
        gpu.pageCliCoinv();
        gpu.pageTAz();
        gpu.aggiornaTeamCliDim();
        gpu.aggiornaTeamVendTrattDim();
        gpu.pageAggPrg();

        //Test.stopTest();
        //decommented all from here

        gpu.pageAggTrattative();
        gpu.pageAggTrattativeCh();


        gpu.selectedFTCDim = '107-MASSIMO ADORNO';

        gpu.pageTeamVendite();
        gpu.pageTeamClienti();
        gpu.pageCliCoinv();
        gpu.pageTAz();

        // Verifico la presenza in Team Clienti del ftc Dimissionario e lo sostituisco con il Destinatario
        gpu.findCliTeamVerifiche();
        gpu.userFTC = [select Id from user where Z_Cod_FTC_RM__c = '107'];
        Account acc = [select Id from Account where Z_Stato_Cliente__c = 'Attivo' and isDeleted = false limit 1];
        Account accGG = [select Id from Account where Z_MacroCat__c='GG' and isDeleted = false limit 1];
        List<AccountTeamMember> lAccTMhelp = new List<AccountTeamMember>();
        lAccTMhelp = [Select UserId, TeamMemberRole, Id, AccountId
                      From AccountTeamMember
                      Where UserId = :gpu.userFTC.Id limit 1];
        if(lAccTMhelp.isEmpty()) {
            AccountTeamMember AccTMhelp = new AccountTeamMember();
            AccTMhelp.AccountId = acc.Id;
            AccTMhelp.UserId = gpu.userFTC.Id;
            AccTMhelp.TeamMemberRole = 'Retail';
            insert AccTMhelp;
        }
        lAccTMhelp = [Select UserId, TeamMemberRole, Id, AccountId
                      From AccountTeamMember
                      Where UserId = :gpu.userFTC.Id limit 1];
        gpu.lTmemb = lAccTMhelp;

        gpu.aggiornaTeamCliDim();
        gpu.pageBackAggTeamCli();

        // Aggiornamento Team Vendite delle trattative
        gpu.lOppTmemb.clear();
        gpu.findTrattTeamVendVerifiche();
        List<OpportunityTeamMember> otmList = [Select id, Opportunity.StageName, Opportunity.Z_ErogazioneTerminata__c,
                                                Opportunity.Z_Trattativa_Chiusa__c, Opportunity.OwnerId from OpportunityTeamMember limit 10];
        for(OpportunityTeamMember otm: otmList){
            system.debug('§§§oOpportunity.StageName: '+otm.Opportunity.StageName);
            system.debug('§§§Opportunity.Z_ErogazioneTerminata__c: '+otm.Opportunity.Z_ErogazioneTerminata__c);
            system.debug('§§§Opportunity.Z_Trattativa_Chiusa__c: '+otm.Opportunity.Z_Trattativa_Chiusa__c);
            system.debug('§§§Opportunity.OwnerId: '+otm.Opportunity.OwnerId);
        }
        if(gpu.lOppTmemb.isEmpty()) {
            OpportunityTeamMember OppTM = new OpportunityTeamMember();
            OpportunityTeamMember OppTMNew = new OpportunityTeamMember();
            OppTM = [Select UserId, TeamMemberRole, OpportunityId, Opportunity.Name, Opportunity.Z_IDtrattativa__c, User.Name
                     From OpportunityTeamMember
                     where Opportunity.StageName IN (:Cost.STAGE_NAME_VINTA,:Cost.STAGE_NAME_NEGOZIAZIONE)
                     and Opportunity.Z_ErogazioneTerminata__c = false
                     and Opportunity.Z_Trattativa_Chiusa__c = false
                     and Opportunity.OwnerId != :gpu.userFTC.Id limit 1];
            //OppTMNew = OppTM.clone(false,false);
            //OppTMNew.UserId = gpu.userFTC.Id;
            //insert OppTMNew;
            //gpu.lOppTmemb.add(OppTMNew);
            // Commentato per utente non più attivo
        }
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M2';

        gpu.eliminaTeamVendite = FALSE;
        gpu.riassegnaTeamVendite = TRUE;
        gpu.aggiornaTeamVendTrattDim();

        gpu.eliminaTeamVendite = TRUE;
        gpu.riassegnaTeamVendite = FALSE;
        gpu.aggiornaTeamVendTrattDim();

        gpu.pageBackAggTeamVen();
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';

        gpu.pageAggPrg();
        gpu.deselTuttiPrg();
        gpu.selTuttiPrg();
        gpu.salvaPrg();
        gpu.pageBackPrg();

        

        Trattativa__c theTrattativa;
        theTrattativa = TestMethod_Data.createTrattativaGenericNOInsert('03', Cost.CANALE_SELLOUT,
                Cost.FAMIGLIA, Cost.NEGOZIAZIONE_06, 'MR01', acc);
        //Trattativa
        theTrattativa.ownerId= [select Id from user where Z_Cod_FTC_RM__c = '107' limit 1].Id;
        theTrattativa.Cliente__c = acc.Id;
        theTrattativa.Periodo_Dal__c= Date.newInstance(2009, 01, 01);
        theTrattativa.Periodo_Al__c=Date.newInstance(2011, 12, 31);
        theTrattativa.Mese_Dal__c='01';
        theTrattativa.Mese_Al__c='12';
        theTrattativa.TrattativaOneShot__c= false;
        theTrattativa.Sede_Invio_MO_NC__c=acc.Id;
        theTrattativa.GG_Punto_Vendita__c = accGG.Id;
        theTrattativa.Sede_Invio_MO_NC__c = accGG.id;
        theTrattativa.Fatturato_Completato__c = false;
        theTrattativa.Z_Approv_scost1__c = false;
        theTrattativa.UltimoPeriodoScostamento__c = 0;
        theTrattativa.Tipo_Trattativa__c = '06';
        theTrattativa.Canale__c = 'Sell out';
        theTrattativa.Template_Promo__c = true;
        
        insert theTrattativa;
        
        Trattativa__c theTrattativa2;
        theTrattativa2 = TestMethod_Data.createTrattativaGenericNOInsert('07', Cost.CANALE_SELLOUT,
                Cost.FAMIGLIA, Cost.NEGOZIAZIONE_06, 'MR01', acc);
        //Trattativa
        theTrattativa2.ownerId= [select Id from user where Z_Cod_FTC_RM__c = '107' limit 1].Id;
        theTrattativa2.Cliente__c = acc.Id;
        theTrattativa2.Periodo_Dal__c= Date.newInstance(2009, 01, 01);
        theTrattativa2.Periodo_Al__c=Date.newInstance(2011, 12, 31);
        theTrattativa2.Mese_Dal__c='01';
        theTrattativa2.Mese_Al__c='12';
        theTrattativa2.TrattativaOneShot__c= false;
        theTrattativa2.Sede_Invio_MO_NC__c=acc.Id;
        theTrattativa2.GG_Punto_Vendita__c = acc.Id;
        theTrattativa2.Fatturato_Completato__c = false;
        theTrattativa2.Z_Approv_scost1__c = false;
        theTrattativa2.UltimoPeriodoScostamento__c = 0;
        theTrattativa2.Trattativa_Chiusa__c = true;
        theTrattativa2.Template_Promo__c = true;

        //22/12/2020:fpini:aggiornamento validation rule extrasconto
        try {
            insert theTrattativa2;
        } catch (Exception e) {
            System.debug('Exception: ' + e.getStackTraceString());
        }

        gpu.pageAggNewTrattative();
        gpu.findTrattCh();
        gpu.selTutteNewTratt();
        gpu.deselTutteNewTratt();
        gpu.selTutteNewTratt();
        gpu.salvaNewTratt();

        gpu.pageAggNewTrattativeCh();
        gpu.findNewTrattCh();
        gpu.selTutteNewTratt();
        gpu.salvaNewTratt();





        //18/10/2013:ABorsani: commentato per evitare raggiungimento limiti SOQL
        /*
        test.StartTest();
        gpu.pageAggTrattative();
        gpu.deselTutteTratt();
        gpu.selTutteTratt();
        gpu.salvaTratt();
        gpu.salvaTrattCh();
        gpu.pageBackTratt();

        // Seleziono un progetto, gli aggiungo nel Team Azione l'utente desiderato, salvo ed elimino
        gpu.pageTAz();
        gpu.deselTuttiTAz();
        Z_Team_Azione__c tAz = New Z_Team_Azione__c();
        Z_Team_Azione__c tAzNew = New Z_Team_Azione__c();
        Z_Progetto__c prg = [select Id, Name, Z_Stato_dell_Opportunit__c, Z_ID_Opportunit__c
                             from Z_Progetto__c
                             where Z_Stato_dell_Opportunit__c != 'CHIUSA'
                             and OwnerID != :gpu.userFTC.Id limit 1];
        tAz = [Select Id, Z_Ruolo_Venditore__c, Z_Utente__c
               from Z_Team_Azione__c
               where Z_Progetto__c = :prg.Id limit 1];
        String ftcCode = gpu.selectedFTCDim.substring(0,gpu.selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = [select Id from user where Z_Cod_FTC_RM__c = :ftcCode].Id;
        tAzNew = tAz.clone(false,false);
        tAzNew.Z_Ruolo_Venditore__c = 'Team';
        tAzNew.Z_Utente__c = IDftcDim;
        tAzNew.Z_Progetto__c = prg.Id;
        insert tAzNew;
        List<Z_Team_Azione__c> ltAzNew2 = [Select Id, Z_Ruolo_Venditore__c, Z_Utente__c
                                           from Z_Team_Azione__c
                                           where Z_Progetto__c = :prg.Id];
        gpu.findTeamAz();
        gpu.selTuttiTAz();

        gpu.salvaTeamAz();
        gpu.selTuttiTAz();
        gpu.eliminaTeamAz();
        gpu.pageBackPrg();

        // Aggiorno i Clienti Coinvolti
        gpu.pageCliCoinv();
        gpu.deselTuttiClCoinv();
        gpu.selTuttiClCoinv();
        gpu.salvaClCoinv();
        gpu.pageBackPrg();

        gpu.pageBackDim();
        */
        test.StopTest();
    }

    static testMethod void testGestioneParcoUtenti_008_Bis(){
        
        WFCAFGUtilities.stop = false;

        Test.startTest();

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();

        gpu.selectedRegion = 'M1';
        gpu.isNotFTC = true;
        gpu.isNotFTC = false;

        gpu.selectedFTCDim = '107-MASSIMO ADORNO';
        gpu.selectedFTC = '104-ALESSANDRO AGLIATI';

        gpu.pageTeamVendite();
        gpu.pageTeamClienti();
        gpu.pageCliCoinv();
        gpu.pageTAz();

        // Verifico la presenza in Team Clienti del ftc Dimissionario e lo sostituisco con il Destinatario
        gpu.findCliTeamVerifiche();
        gpu.userFTC = new User(Id=userInfo.getUserId());/*[select Id from user where Z_Cod_FTC_RM__c = '107'];*/
        Account acc = [select Id
        from Account
        /*where Z_Stato_Cliente__c = 'Attivo' and isDeleted = false */
        limit 1];
        
        //
        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prj = TestMethod_Data.createProgetto();
        prj.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prj.RecordTypeId = rt[0].Id;
        prj.Z_Account__c = acc.Id;
        prj.Z_Nazione__c = 'IT';
        prj.Name = 'Prj';
        prj.Z_Nazione__c = 'IT';
        insert prj;
        //
        
        List<AccountTeamMember> lAccTMhelp = new List<AccountTeamMember>();
        lAccTMhelp = [Select UserId, TeamMemberRole, Id, AccountId
        From AccountTeamMember
        Where UserId = :gpu.userFTC.Id limit 1];

        if(lAccTMhelp.isEmpty()) {
            AccountTeamMember AccTMhelp = new AccountTeamMember();
            AccTMhelp.AccountId = acc.Id;
            AccTMhelp.UserId = gpu.userFTC.Id;
            AccTMhelp.TeamMemberRole = 'Retail';
            insert AccTMhelp;
        }

        lAccTMhelp = [Select UserId, TeamMemberRole, Id, AccountId
        From AccountTeamMember
        Where UserId = :gpu.userFTC.Id limit 1];
        gpu.lTmemb = lAccTMhelp;

        //gpu.aggiornaTeamCliDim();
        gpu.pageBackAggTeamCli();

        // Aggiornamento Team Vendite delle trattative
        gpu.lOppTmemb.clear();
        gpu.findTrattTeamVendVerifiche();
        if(gpu.lOppTmemb.isEmpty()) {
            OpportunityTeamMember OppTM = new OpportunityTeamMember();
            OpportunityTeamMember OppTMNew = new OpportunityTeamMember();
            /*OppTM = [Select UserId, TeamMemberRole, OpportunityId, Opportunity.Name, Opportunity.Z_IDtrattativa__c, User.Name
                     From OpportunityTeamMember
                     where Opportunity.StageName IN (:Cost.STAGE_NAME_VINTA,:Cost.STAGE_NAME_NEGOZIAZIONE)
                     and Opportunity.Z_ErogazioneTerminata__c = false
                     and Opportunity.Z_Trattativa_Chiusa__c = false
                     and Opportunity.OwnerId != :gpu.userFTC.Id
                      limit 1];
            */
            //OppTMNew = OppTM.clone(false,false);
            //OppTMNew.UserId = gpu.userFTC.Id;
            //insert OppTMNew;
            //gpu.lOppTmemb.add(OppTMNew);
            // Commentato per utente non più attivo
        }
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M2';

        gpu.eliminaTeamVendite = FALSE;
        gpu.riassegnaTeamVendite = TRUE;
        //gpu.aggiornaTeamVendTrattDim();

        gpu.eliminaTeamVendite = TRUE;
        gpu.riassegnaTeamVendite = FALSE;
        //gpu.aggiornaTeamVendTrattDim();

        gpu.pageBackAggTeamVen();
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';

        gpu.pageAggPrg();
        gpu.deselTuttiPrg();
        gpu.selTuttiPrg();
        gpu.salvaPrg();
        gpu.pageBackPrg();

        gpu.pageAggTrattative();
        gpu.deselTutteTratt();
        gpu.selTutteTratt();
        gpu.salvaTratt();
        gpu.salvaTrattCh();
        gpu.pageBackTratt();

        // Seleziono un progetto, gli aggiungo nel Team Azione l'utente desiderato, salvo ed elimino
        gpu.pageTAz();
        //gpu.deselTuttiTAz();
        Z_Team_Azione__c tAz = New Z_Team_Azione__c();
        Z_Team_Azione__c tAzNew = New Z_Team_Azione__c();
        Z_Progetto__c prg = [select Id, Name, Z_Stato_dell_Opportunit__c, Z_ID_Opportunit__c
        from Z_Progetto__c
        //where Z_Stato_dell_Opportunit__c != 'CHIUSA'
        //and OwnerID != :gpu.userFTC.Id
        limit 1];

        List<Z_Team_Azione__c> LISTtAz = [Select Id, Z_Ruolo_Venditore__c, Z_Utente__c
        from Z_Team_Azione__c
        where Z_Progetto__c = :prg.Id limit 1];
        tAz = LISTtAz[0];
        String ftcCode = gpu.selectedFTCDim.substring(0,gpu.selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = [select Id from user where Z_Cod_FTC_RM__c = :ftcCode].Id;
        tAzNew = tAz.clone(false,false);
        tAzNew.Z_Ruolo_Venditore__c = 'Team';
        tAzNew.Z_Utente__c = IDftcDim;
        tAzNew.Z_Progetto__c = prg.Id;
        insert tAzNew;
        List<Z_Team_Azione__c> ltAzNew2 = [Select Id, Z_Ruolo_Venditore__c, Z_Utente__c
        from Z_Team_Azione__c
        where Z_Progetto__c = :prg.Id];
        gpu.findTeamAz();
        gpu.selTuttiTAz();

        gpu.salvaTeamAz();
        gpu.selTuttiTAz();
        gpu.eliminaTeamAz();
        gpu.pageBackPrg();

        // Aggiorno i Clienti Coinvolti
        gpu.pageCliCoinv();
        //gpu.deselTuttiClCoinv();
        //gpu.selTuttiClCoinv();
        //gpu.salvaClCoinv();
        gpu.pageBackPrg();

        gpu.pageBackDim();

        Test.StopTest();
    }
    
    // *** Gestione ERRORI ed eccezioni ***
    static testMethod void testGestioneParcoUtenti_009(){

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        gpu.pageFTC_FTC = '/apex/cambioParcoFTCFTC';
        PageReference prFTC_FTC = Page.cambioParcoFtcFtc;
        Test.setCurrentPage(prFTC_FTC);

        // Riga 570 - faccio scattare il msg di dim = dest
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.ragSociale = '';
        gpu.macrocategoria = 'IQ';
        gpu.prov = 'SV';
        gpu.selectedFTCDest = '107-MASSIMO ADORNO';
        gpu.selectedFTC = '107-MASSIMO ADORNO';
        gpu.find();

    }

    static testMethod void testGestioneParcoUtenti_010(){

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        gpu.pageFTC_FTC = '/apex/cambioParcoFTCFTC';
        PageReference prFTC_FTC = Page.cambioParcoFtcFtc;
        Test.setCurrentPage(prFTC_FTC);

        // Riga 593 - faccio scattare il msg di rag_soc troppo corta
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.ragSociale = 'XX';
        gpu.macrocategoria = 'IQ';
        gpu.prov = 'SV';
        gpu.selectedFTCDest = '104-MASSIMO ADORNO';
        gpu.selectedFTC = '107-MASSIMO ADORNO';
        gpu.find();

    }

    static testMethod void testGestioneParcoUtenti_011(){

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        gpu.pageFTC_FTC = '/apex/cambioParcoRegionFTC';
        PageReference prREG_FTC = Page.cambioParcoRegionFtc;
        Test.setCurrentPage(prREG_FTC);

        // Riga 630 - faccio scattare il msg di superamento numero massimo clienti estraibili
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.ragSociale = '';
        gpu.macrocategoria = 'IQ';
        gpu.prov = '';
        gpu.selectedFTCDest = '104-MASSIMO ADORNO';
        gpu.selectedFTC = '107-MASSIMO ADORNO';
        gpu.find();

    }

    static testMethod void testGestioneParcoUtenti_012(){

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        gpu.pageFTC_FTC = '/apex/cambioParcoRegionFTC';
        PageReference prREG_FTC = Page.cambioParcoRegionFtc;
        Test.setCurrentPage(prREG_FTC);

        // Riga 668 - faccio scattare le pagine
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.ragSociale = '';
        gpu.macrocategoria = 'IQ';
        gpu.prov = 'SV';
        gpu.selectedFTCDest = '104-MASSIMO ADORNO';
        gpu.selectedFTC = '107-MASSIMO ADORNO';
        gpu.prevNextAcc='';
        gpu.find();
        gpu.prevNextAcc='next';
        gpu.find();
        gpu.prevNextAcc='prev';
        gpu.find();

        // Riga 720 - se non seleziono nessun filtro
        gpu.selectedRegion = '';
        gpu.ragSociale = '';
        gpu.macrocategoria = '';
        gpu.prov = '';
        gpu.find();

    }

    static testMethod void testGestioneParcoUtenti_013(){

        // Gestione CheckBox
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        gpu.inputCheckName = 'checkRiassTeamCli';
        gpu.gestioneCheckBox();
        gpu.inputCheckName = 'checkElimTeamCli';
        gpu.gestioneCheckBox();
        gpu.inputCheckName = 'checkRiassTeamVend';
        gpu.gestioneCheckBox();
        gpu.inputCheckName = 'checkElimTeamVend';
        gpu.gestioneCheckBox();
    }

    static testMethod void testGestioneParcoUtenti_014(){

        // Gestione superamento del Test
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        gpu.forTest();
    }

    // Esecuzione del BATCH TEAM AZIONE
    /*
    static testMethod void testGestioneParcoUtenti_015(){

        GestioneParcoClienti__c cGestioneParcoCli = new GestioneParcoClienti__c();
        List<GestioneParcoClienti__c> gpOldList = [select Id, setupOwnerId , flag_disattiva_trigger_e_reg_conv__c from GestioneParcoClienti__c
                                                   where setupOwnerId = :UserInfo.getUserId()];
        if(!gpOldList.isEmpty()) {
            gpOldList[0].flag_disattiva_trigger_e_reg_conv__c = true;
            update gpOldList[0];
        } else {
            cGestioneParcoCli.flag_disattiva_trigger_e_reg_conv__c = true;
            cGestioneParcoCli.setupOwnerId = UserInfo.getUserId();
            insert cGestioneParcoCli;
        }

        // Stabilisco gli ftc origine e destinazione
        String IDftc = [select Id from user where Z_Cod_FTC_RM__c = '84'].Id;
        String IDftcDest = [select Id from user where Z_Cod_FTC_RM__c = '104'].Id;

        // Recupero un TAz 'Team' da un progetto non chiuso avente titolare l'ftc origine
        List<Z_Team_Azione__c> ltAz = [Select Id, Z_Ruolo_Venditore__c, Z_Utente__c, Z_Progetto__c
                                       from Z_Team_Azione__c
                                       where Z_Ruolo_Venditore__c = 'Team'
                                       and Z_Progetto__r.OwnerId = :IDftc
                                       and Z_Progetto__r.Z_Stato_dell_Opportunit__c != 'CHIUSA'
                                       and Z_Progetto__r.Z_Stato_dell_Opportunit__c != 'SOSPESA' limit 1];

        // Verifico che esista almeno 1 TAZ di un progetto non chiuso in cui il venditore associato
        // sia l'ftc origine ed abbia ruolo 'team' altrimenti non eseguo il BATCH
        if(!ltAz.isEmpty()) {

            // Lancio il BATCH per l'ftc origine e quello di destinazione selezionati
            BatchGestioneParco_PRGTeamAz aggTeamAz = new BatchGestioneParco_PRGTeamAz();
            aggTeamAz.IDftc = IDftcDest;
            aggTeamAz.IDrm = IDftc;
            aggTeamAz.email = [Select Id, Email, Alias From User u Where Id = :UserInfo.GetUserId()].Email;

            // Non specifico il numero perché nei Test si esegue 1 volta sola
            ID batchprocessid = Database.executeBatch(aggTeamAz);
        }
    }
    */
    //Escudo: 25/11/2016 commentato perchè va in errore un rilascio in prod:
    /*
    // Esecuzione del BATCH CLIENTI COINVOLTI (1)
    static testMethod void testGestioneParcoUtenti_016(){
		// Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

        GestioneParcoClienti__c cGestioneParcoCli = new GestioneParcoClienti__c();
        List<GestioneParcoClienti__c> gpOldList = [select Id, setupOwnerId , flag_disattiva_trigger_e_reg_conv__c from GestioneParcoClienti__c
                                                   where setupOwnerId = :UserInfo.getUserId()];
        if(!gpOldList.isEmpty()) {
            gpOldList[0].flag_disattiva_trigger_e_reg_conv__c = true;
            update gpOldList[0];
        } else {
            cGestioneParcoCli.flag_disattiva_trigger_e_reg_conv__c = true;
            cGestioneParcoCli.setupOwnerId = UserInfo.getUserId();
            insert cGestioneParcoCli;
        }

        // Stabilisco gli ftc origine e destinazione
        String IDftc = [select Id from user where Z_Cod_FTC_RM__c = '84'].Id;
        String IDftcDest = [select Id from user where Z_Cod_FTC_RM__c = '104'].Id;

        // Recupero un CC=acc da un progetto non chiuso avente titolare l'ftc origine
        List<Z_Clienti_Coinvolti__c> lCC = [Select Id, Z_Account__c, Z_Utente__c, Z_Titolare_Cliente__c, Z_Progetto__c
                                            from Z_Clienti_Coinvolti__c
                                            where Z_Progetto__r.OwnerId = :IDftc
                                            and Z_Progetto__r.Z_Stato_dell_Opportunit__c != 'CHIUSA'
                                            and Z_Progetto__r.Z_Stato_dell_Opportunit__c != 'SOSPESA' limit 1];

        List<String> lID = New List<String>();
        for(Z_Clienti_Coinvolti__c cc : lCC)
            lID.add(cc.Z_Account__c);
        List<Account> lAcc = [select Id, Name from Account where Id IN :lID];

        // Alzo il flag che identifica che il BATCH è in esecuzione
        Z_GestioneParcoClienti_BATCH__c gpc = new Z_GestioneParcoClienti_BATCH__c();
        List<Z_GestioneParcoClienti_BATCH__c> gpcBatchList = [select Id, Z_UserId__c , Z_flag_Batch_PRG_CC_ATTIVO__c
                                                              from Z_GestioneParcoClienti_BATCH__c
                                                              where Z_UserId__c = :UserInfo.getUserId()];
        if(!gpcBatchList.isEmpty()) {
            gpcBatchList[0].Z_flag_Batch_PRG_CC_ATTIVO__c = true;
            update gpcBatchList[0];
        } else {
            gpc.Z_flag_Batch_PRG_CC_ATTIVO__c = true;
            gpc.Z_UserId__c = UserInfo.getUserId();
            insert gpc;
        }

        // Lancio il BATCH per l'ftc origine e quello di destinazione selezionati
        BatchGestioneParco_PRGCliCoinv aggCC1 = new BatchGestioneParco_PRGCliCoinv();
        aggCC1.IDftc = IDftcDest;
        aggCC1.IDrm = IDftc;
        aggCC1.accSel = lAcc;
        aggCC1.page = '/apex/cambioParcoFTCFTC';
        aggCC1.email = [Select Id, Email, Alias From User u Where Id = :UserInfo.GetUserId()].Email;

        // Non specifico il numero perché nei Test si esegue 1 volta sola
        ID batchprocessid1 = Database.executeBatch(aggCC1);
    }
    */
    static testMethod void testGestioneParcoUtenti_015(){

        Test.startTest();

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();

        // Imposto le condizioni per il caso DIMISSIONARIO
        gpu.pageDimissionario = '/apex/cambioTitolaritaDimissionario';
        PageReference prDIM = Page.cambioTitolaritaDimissionario;
        Test.setCurrentPage(prDIM);

        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.isNotFTC = true;
        gpu.pageDimissionario();
        gpu.isNotFTC = false;
        gpu.pageDimissionario();

        gpu.selectedFTCDim = '107-MASSIMO ADORNO';
        gpu.selectedFTC = '951-ALESSANDRO AGLIATI';

        gpu.findTratt();
        gpu.annoDal = '-';
        gpu.annoAl = '-';
        gpu.findTrattCh();
        gpu.annoDal = '2009';
        gpu.annoAl = '-';
        gpu.findTrattCh();
        gpu.annoDal = '2010';
        gpu.annoAl = '2009';
        gpu.findTrattCh();
        System.debug('Date.today().addYears(-2).Year(): '+Date.today().addYears(-2).Year());
        gpu.annoDal = String.valueOf(Date.today().addYears(-2).Year());
        gpu.annoAl = String.valueOf(Date.today().addYears(2).Year());
        gpu.cliTrattCh = 'ELE';
        gpu.findTrattCh();
        gpu.findPrg();
        gpu.findClCoinv();
        gpu.findTeamAz();

        gpu.pageTeamVendite();
        gpu.pageTeamClienti();
        gpu.pageCliCoinv();
        gpu.pageTAz();
        gpu.aggiornaTeamCliDim();
        gpu.aggiornaTeamVendTrattDim();
        gpu.pageAggPrg();
        gpu.pageAggTrattative();
        gpu.pageAggTrattativeCh();
        gpu.selectedFTCDim = '107-MASSIMO ADORNO';

        gpu.pageTeamVendite();
        gpu.pageTeamClienti();
        gpu.pageCliCoinv();
        gpu.pageTAz();

        Test.stopTest();

    }
    
    static testMethod void testGestioneParcoUtenti_016(){
        
        Test.startTest();
        
        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;
        
        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        
        // Imposto le condizioni per il caso DIMISSIONARIO
        gpu.pageDimissionario = '/apex/cambioTitolaritaDimissionario';
        PageReference prDIM = Page.cambioTitolaritaDimissionario;
        Test.setCurrentPage(prDIM);
        
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        gpu.isNotFTC = true;
        gpu.pageDimissionario();
        gpu.isNotFTC = false;
        gpu.pageDimissionario();
        
        gpu.selectedFTCDim = '107-MASSIMO ADORNO';
        gpu.selectedFTC = '110-FABRIZIO NITTI';
        
        gpu.findTratt();
        gpu.annoDal = '2009';
        gpu.annoAl = '2011';
        gpu.cliTrattCh = 'ELE';
        gpu.findTrattCh();
        gpu.findPrg();
        gpu.findClCoinv();
        gpu.findTeamAz();
        
        gpu.selectedFTCDim = gpu.selectedFTC;
        gpu.pageTeamVendite();
        gpu.pageTeamClienti();
        gpu.pageCliCoinv();
        gpu.pageTAz();
        gpu.aggiornaTeamCliDim();
        gpu.aggiornaTeamVendTrattDim();
        gpu.pageAggPrg();
        gpu.pageAggTrattative();
        gpu.pageAggTrattativeCh();
        gpu.selectedFTCDim = '107-MASSIMO ADORNO';
        
        //decommented all from here
        gpu.pageTeamVendite();
        gpu.pageTeamClienti();
        gpu.pageCliCoinv();
        gpu.pageTAz();
        
        Test.stopTest();
        /*
        // Verifico la presenza in Team Clienti del ftc Dimissionario e lo sostituisco con il Destinatario
        gpu.findCliTeamVerifiche();
        gpu.userFTC = [select Id from user where Z_Cod_FTC_RM__c = '107'];
        Account acc = [select Id from Account where Z_Stato_Cliente__c = 'Attivo' and isDeleted = false limit 1];
        List<AccountTeamMember> lAccTMhelp = new List<AccountTeamMember>();
        lAccTMhelp = [Select UserId, TeamMemberRole, Id, AccountId
                      From AccountTeamMember
                      Where UserId = :gpu.userFTC.Id limit 1];
        if(lAccTMhelp.isEmpty()) {
            AccountTeamMember AccTMhelp = new AccountTeamMember();
            AccTMhelp.AccountId = acc.Id;
            AccTMhelp.UserId = gpu.userFTC.Id;
            AccTMhelp.TeamMemberRole = 'Retail';
            insert AccTMhelp;
        }
        lAccTMhelp = [Select UserId, TeamMemberRole, Id, AccountId
                      From AccountTeamMember
                      Where UserId = :gpu.userFTC.Id limit 1];
        gpu.lTmemb = lAccTMhelp;

        gpu.aggiornaTeamCliDim();
        gpu.pageBackAggTeamCli();

        // Aggiornamento Team Vendite delle trattative
        gpu.lOppTmemb.clear();
        gpu.findTrattTeamVendVerifiche();
        if(gpu.lOppTmemb.isEmpty()) {
            OpportunityTeamMember OppTM = new OpportunityTeamMember();
            OpportunityTeamMember OppTMNew = new OpportunityTeamMember();
            OppTM = [Select UserId, TeamMemberRole, OpportunityId, Opportunity.Name, Opportunity.Z_IDtrattativa__c, User.Name
                     From OpportunityTeamMember
                     where Opportunity.StageName IN (:Cost.STAGE_NAME_VINTA,:Cost.STAGE_NAME_NEGOZIAZIONE)
                     and Opportunity.Z_ErogazioneTerminata__c = false
                     and Opportunity.Z_Trattativa_Chiusa__c = false
                     and Opportunity.OwnerId != :gpu.userFTC.Id limit 1];
            //OppTMNew = OppTM.clone(false,false);
            //OppTMNew.UserId = gpu.userFTC.Id;
            //insert OppTMNew;
            //gpu.lOppTmemb.add(OppTMNew);
            // Commentato per utente non più attivo
        }
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M2';

        gpu.eliminaTeamVendite = FALSE;
        gpu.riassegnaTeamVendite = TRUE;
        gpu.aggiornaTeamVendTrattDim();

        gpu.eliminaTeamVendite = TRUE;
        gpu.riassegnaTeamVendite = FALSE;
        gpu.aggiornaTeamVendTrattDim();

        gpu.pageBackAggTeamVen();
        //27/06/18, EScudo: Changed Region with Area
        //gpu.selectedRegion = 'R01';
        gpu.selectedRegion = 'M1';
        //18/10/2013:ABorsani: commentato per eviatre raggiungimento limiti SOQL
        test.StartTest();
        gpu.pageAggPrg();
        gpu.deselTuttiPrg();
        gpu.selTuttiPrg();
        gpu.salvaPrg();
        gpu.pageBackPrg();


        gpu.pageAggTrattative();
        gpu.deselTutteTratt();
        gpu.selTutteTratt();

        gpu.salvaTratt();
        gpu.salvaTrattCh();
        gpu.pageBackTratt();

        // Seleziono un progetto, gli aggiungo nel Team Azione l'utente desiderato, salvo ed elimino
        gpu.pageTAz();
        gpu.deselTuttiTAz();
        Z_Team_Azione__c tAz = New Z_Team_Azione__c();
        Z_Team_Azione__c tAzNew = New Z_Team_Azione__c();
        Z_Progetto__c prg = [select Id, Name, Z_Stato_dell_Opportunit__c, Z_ID_Opportunit__c
                             from Z_Progetto__c
                             where Z_Stato_dell_Opportunit__c != 'CHIUSA'
                             and OwnerID != :gpu.userFTC.Id limit 1];
        List<Z_Team_Azione__c> LISTtAz = [Select Id, Z_Ruolo_Venditore__c, Z_Utente__c
               from Z_Team_Azione__c
               where Z_Progetto__c = :prg.Id limit 1];
        tAz = LISTtAz[0];
        String ftcCode = gpu.selectedFTCDim.substring(0,gpu.selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = [select Id from user where Z_Cod_FTC_RM__c = :ftcCode].Id;
        tAzNew = tAz.clone(false,false);
        tAzNew.Z_Ruolo_Venditore__c = 'Team';
        tAzNew.Z_Utente__c = IDftcDim;
        tAzNew.Z_Progetto__c = prg.Id;
        insert tAzNew;
        List<Z_Team_Azione__c> ltAzNew2 = [Select Id, Z_Ruolo_Venditore__c, Z_Utente__c
                                           from Z_Team_Azione__c
                                           where Z_Progetto__c = :prg.Id];
        gpu.findTeamAz();
        gpu.selTuttiTAz();

        gpu.salvaTeamAz();
        gpu.selTuttiTAz();
        gpu.eliminaTeamAz();
        gpu.pageBackPrg();

        // Aggiorno i Clienti Coinvolti
        gpu.pageCliCoinv();
        gpu.deselTuttiClCoinv();
        gpu.selTuttiClCoinv();
        gpu.salvaClCoinv();
        gpu.pageBackPrg();

        gpu.pageBackDim();

        test.StopTest();
        */
    
    }
    
    static testMethod void testGestioneParcoUtenti_016Bis(){
        
        Test.startTest();
        
        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;
        
        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        
        // Imposto le condizioni per il caso DIMISSIONARIO
        gpu.pageDimissionario = '/apex/cambioTitolaritaDimissionario';
        PageReference prDIM = Page.cambioTitolaritaDimissionario;
        Test.setCurrentPage(prDIM);
        
        gpu.selectedRegion = 'M1';
        gpu.isNotFTC = false;
        gpu.annoDal = '2009';
        gpu.annoAl = '2011';
        gpu.cliTrattCh = 'ELE';
        gpu.selectedFTCDim = gpu.selectedFTC;
        gpu.selectedFTCDim = '107-MASSIMO ADORNO';
        gpu.selectedFTC = '104-ALESSANDRO AGLIATI';
        
        // Verifico la presenza in Team Clienti del ftc Dimissionario e lo sostituisco con il Destinatario
        gpu.findCliTeamVerifiche();
        gpu.userFTC = [select Id from user where Z_Cod_FTC_RM__c = '107'];
        Account acc = [select Id from Account where Z_Stato_Cliente__c = 'Attivo' and isDeleted = false limit 1];
        List<AccountTeamMember> lAccTMhelp = new List<AccountTeamMember>();
        lAccTMhelp = [Select UserId, TeamMemberRole, Id, AccountId
        From AccountTeamMember
        Where UserId = :gpu.userFTC.Id limit 1];
        if(lAccTMhelp.isEmpty()) {
            AccountTeamMember AccTMhelp = new AccountTeamMember();
            AccTMhelp.AccountId = acc.Id;
            AccTMhelp.UserId = gpu.userFTC.Id;
            AccTMhelp.TeamMemberRole = 'Retail';
            insert AccTMhelp;
        }
        lAccTMhelp = [Select UserId, TeamMemberRole, Id, AccountId
        From AccountTeamMember
        Where UserId = :gpu.userFTC.Id limit 1];
        gpu.lTmemb = lAccTMhelp;
        gpu.riassegnaTeamCli = false;
        gpu.eliminaTeamCli = false;
        gpu.aggiornaTeamCliDim();
        gpu.pageBackAggTeamCli();
        
        // Aggiornamento Team Vendite delle trattative
        //gpu.lOppTmemb.clear();
        gpu.findTrattTeamVendVerifiche();
        if(gpu.lOppTmemb.isEmpty()) {
            OpportunityTeamMember OppTM = new OpportunityTeamMember();
            OpportunityTeamMember OppTMNew = new OpportunityTeamMember();
            OppTM = [Select UserId, TeamMemberRole, OpportunityId, Opportunity.Name, Opportunity.Z_IDtrattativa__c, User.Name
            From OpportunityTeamMember
            where Opportunity.StageName IN (:Cost.STAGE_NAME_VINTA,:Cost.STAGE_NAME_NEGOZIAZIONE)
            and Opportunity.Z_ErogazioneTerminata__c = false
            and Opportunity.Z_Trattativa_Chiusa__c = false
            and Opportunity.OwnerId != :gpu.userFTC.Id limit 1];
        }
        
        gpu.selectedRegion = 'M2';
        
        gpu.eliminaTeamVendite = FALSE;
        gpu.riassegnaTeamVendite = TRUE;
        gpu.aggiungiTeamVendite = false;
        gpu.aggiornaTeamVendTrattDim();
        
        gpu.eliminaTeamVendite = TRUE;
        gpu.riassegnaTeamVendite = FALSE;
        gpu.aggiornaTeamVendTrattDim();
        
        gpu.pageBackAggTeamVen();
        
        gpu.selectedRegion = 'M1';
        
        gpu.pageAggPrg();
        gpu.deselTuttiPrg();
        gpu.selTuttiPrg();
        gpu.salvaPrg();
        gpu.pageBackPrg();
        
        gpu.pageAggTrattative();
        gpu.deselTutteTratt();
        gpu.selTutteTratt();
        
        gpu.salvaTratt();
        gpu.salvaTrattCh();
        gpu.pageBackTratt();
        
        // Seleziono un progetto, gli aggiungo nel Team Azione l'utente desiderato, salvo ed elimino
        gpu.pageTAz();
        gpu.customTeamAzTrovati = new List<gestioneParcoUtenti.CustomTeamAzione>();
        gpu.deselTuttiTAz();
        
        initLavoro();
        
        Z_Team_Azione__c tAz = New Z_Team_Azione__c();
        Z_Team_Azione__c tAzNew = New Z_Team_Azione__c();
        Z_Progetto__c prg = [select Id, Name, Z_Stato_dell_Opportunit__c, Z_ID_Opportunit__c
        from Z_Progetto__c
        where Z_Stato_dell_Opportunit__c != 'CHIUSA'
        and OwnerID != :gpu.userFTC.Id limit 1];
        List<Z_Team_Azione__c> LISTtAz = [Select Id, Z_Ruolo_Venditore__c, Z_Utente__c
        from Z_Team_Azione__c
        where Z_Progetto__c = :prg.Id limit 1];
        tAz = LISTtAz[0];
        String ftcCode = gpu.selectedFTCDim.substring(0,gpu.selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = [select Id from user where Z_Cod_FTC_RM__c = :ftcCode].Id;
        tAzNew = tAz.clone(false,false);
        tAzNew.Z_Ruolo_Venditore__c = 'Team';
        tAzNew.Z_Utente__c = IDftcDim;
        tAzNew.Z_Progetto__c = prg.Id;
        insert tAzNew;
        List<Z_Team_Azione__c> ltAzNew2 = [Select Id, Z_Ruolo_Venditore__c, Z_Utente__c
        from Z_Team_Azione__c
        where Z_Progetto__c = :prg.Id];
        gpu.findTeamAz();
        gpu.selTuttiTAz();
        
        gpu.salvaTeamAz();
        gpu.selTuttiTAz();
        gpu.eliminaTeamAz();
        gpu.pageBackPrg();
        
        // Aggiorno i Clienti Coinvolti
        gpu.pageCliCoinv();
        gpu.customClCoinvTrovati = new List<gestioneParcoUtenti.CustomClientiCoinvolti>();
        gpu.deselTuttiClCoinv();
        gpu.selTuttiClCoinv();
        gpu.salvaClCoinv();
        gpu.pageBackPrg();
        
        gpu.pageBackDim();
        
        Test.stopTest();
    }

    // Esecuzione del BATCH CLIENTI COINVOLTI (2)
    static testMethod void testGestioneParcoUtenti_017(){

        GestioneParcoClienti__c cGestioneParcoCli = new GestioneParcoClienti__c();
        List<GestioneParcoClienti__c> gpOldList = [select Id, setupOwnerId , flag_disattiva_trigger_e_reg_conv__c from GestioneParcoClienti__c
                                                   where setupOwnerId = :UserInfo.getUserId()];
        if(!gpOldList.isEmpty()) {
            gpOldList[0].flag_disattiva_trigger_e_reg_conv__c = true;
            update gpOldList[0];
        } else {
            cGestioneParcoCli.flag_disattiva_trigger_e_reg_conv__c = true;
            cGestioneParcoCli.setupOwnerId = UserInfo.getUserId();
            insert cGestioneParcoCli;
        }

        /* 30/06/2016:ABorsani:commentato per eccezione utente disattivo metodi di test
        // Stabilisco gli ftc origine e destinazione
        String IDftc2 = [select Id from user where Z_Cod_FTC_RM__c = '84'].Id;
        String IDftcDest2 = [select Id from user where Z_Cod_FTC_RM__c = '951'].Id;

        // Recupero un CC=acc da un progetto non chiuso avente titolare l'ftc origine
        List<Z_Clienti_Coinvolti__c> lCC2 = [Select Id, Z_Account__c, Z_Utente__c, Z_Titolare_Cliente__c, Z_Progetto__c
                                             from Z_Clienti_Coinvolti__c
                                             where Z_Progetto__r.OwnerId = :IDftc2
                                             and Z_Progetto__r.Z_Stato_dell_Opportunit__c != 'CHIUSA' limit 1];

        List<String> lID2 = New List<String>();
        for(Z_Clienti_Coinvolti__c cc : lCC2)
            lID2.add(cc.Z_Account__c);
        List<Account> lAcc2 = [select Id, Name from Account where Id IN :lID2];

        // Alzo il flag che identifica che il BATCH è in esecuzione
        Z_GestioneParcoClienti_BATCH__c gpc = new Z_GestioneParcoClienti_BATCH__c();
        List<Z_GestioneParcoClienti_BATCH__c> gpcBatchList = [select Id, Z_UserId__c , Z_flag_Batch_PRG_CC_ATTIVO__c
                                                              from Z_GestioneParcoClienti_BATCH__c
                                                              where Z_UserId__c = :UserInfo.getUserId()];
        if(!gpcBatchList.isEmpty()) {
            gpcBatchList[0].Z_flag_Batch_PRG_CC_ATTIVO__c = true;
            update gpcBatchList[0];
        } else {
            gpc.Z_flag_Batch_PRG_CC_ATTIVO__c = true;
            gpc.Z_UserId__c = UserInfo.getUserId();
            insert gpc;
        }

        // Lancio il BATCH per l'ftc origine R01 e quello di destinazione selezionati
        BatchGestioneParco_PRGCliCoinv aggCC2 = new BatchGestioneParco_PRGCliCoinv();
        aggCC2.IDftc = IDftcDest2;
        aggCC2.IDrm = IDftc2;
        aggCC2.accSel = lAcc2;
        aggCC2.page = '/apex/cambioParcoFTCRegion';
        aggCC2.email = [Select Id, Email, Alias From User u Where Id = :UserInfo.GetUserId()].Email;

        // Non specifico il numero perché nei Test si esegue 1 volta sola
        ID batchprocessid2 = Database.executeBatch(aggCC2);
        */
    }

    static testMethod void testFindTrattCh(){
        
        Test.startTest();
    
        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;
    
        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        
        List<Opportunity> listOppCh = [SELECT   Id
                                        FROM    Opportunity
                                        WHERE   Z_Trattativa_Chiusa__c=true];
    
        user AgliatiUser = [select Id from user where Z_Cod_FTC_RM__c = '951' limit 1];
    
        OpportunityTeamMember otmAgliati = [select Id
                                            from OpportunityTeamMember
                                            where UserId= : AgliatiUser.Id AND
                                                    OpportunityId=:listOppCh[0].Id];
        delete otmAgliati;
        
        update new Opportunity(Id           = listOppCh[0].Id,
                                StageName   = Cost.STAGE_NAME_CHIUSA);
        
        gpu.selectedFTCDim  = '107-MASSIMO ADORNO';
        gpu.selectedFTC     = '951-ALESSANDRO AGLIATI';
        
        Date dt = Date.today();
        
        String sYear    = String.valueOf(dt.year());
        gpu.annoDal     = sYear;
        gpu.annoAl      = sYear;
        
        gpu.findTrattCh();
        
        String debugPrefix = '### '+CLASS_NAME+' ';
        
        system.debug(debugPrefix+'gpu.customTrattativeTrovate.isEmpty() '+gpu.customTrattativeTrovate.isEmpty());
        
        system.assert(!gpu.customTrattativeTrovate.isEmpty());
        
        for(gestioneParcoUtenti.customTrattative tr : gpu.customTrattativeTrovate) {
            tr.sel = true;
        }
    
        system.debug(debugPrefix+'salvaTrattCh START');
        gpu.salvaTrattCh();
        system.debug(debugPrefix+'salvaTrattCh END');
        
        Test.stopTest();
    }
    
    static testMethod void testFindTrattCh_NoDataFound(){
        
        Test.startTest();
        
        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;
        
        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        
        List<Opportunity> listOppCh = [SELECT   Id
                                        FROM    Opportunity
                                        WHERE   Z_Trattativa_Chiusa__c=true];
        
        user AgliatiUser = [select Id from user where Z_Cod_FTC_RM__c = '951' limit 1];
        
        update new Opportunity(Id           = listOppCh[0].Id,
                StageName   = Cost.STAGE_NAME_CHIUSA);
        
        gpu.selectedFTCDim  = '107-MASSIMO ADORNO';
        gpu.selectedFTC     = '951-ALESSANDRO AGLIATI';
        
        Date dt = Date.today();
        
        String sYear    = String.valueOf(dt.year());
        gpu.annoDal     = sYear;
        gpu.annoAl      = sYear;
        
        gpu.findTrattCh();
        
        Test.stopTest();
    }
    
    static testMethod void otherMethods(){
        
        Test.startTest();
        
        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
        
        gpu.inputCheckName = 'checkAggTeamVend';
        gpu.gestioneCheckBox();
    
        gestioneParcoUtenti.CustomClientiCoinvolti  ccc = new gestioneParcoUtenti.CustomClientiCoinvolti(false, new Z_Clienti_Coinvolti__c());
        gpu.customClCoinvTrovati = new List<gestioneParcoUtenti.CustomClientiCoinvolti>{ccc};
        gpu.selTuttiClCoinv();
        gpu.deselTuttiClCoinv();
    
        gestioneParcoUtenti.CustomProgetti          cp  = new gestioneParcoUtenti.CustomProgetti(false, new Z_Progetto__c());
        gpu.customProgettiTrovati = new List<gestioneParcoUtenti.CustomProgetti>{cp};
        gpu.selTuttiPrg();
        gpu.deselTuttiPrg();
        
        gpu.showFilterTratt();
        
        Test.stopTest();
    }
    
    static testMethod void salvaTeamAz(){
    
        Test.startTest();
    
        Account acc = initLavoro();
    
        Z_Progetto__c prg = [SELECT Id
                            FROM    Z_Progetto__c
                            LIMIT 1];
        
        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;
    
        // Recupero la pagina (controller)
        PageReference pr = Page.gestioneParcoUtenti;
        Test.setCurrentPage(pr);
        gestioneParcoUtenti gpu = new gestioneParcoUtenti();
    
        gpu.selectedRegion = 'M1';
        gpu.isNotFTC = false;
    
        gpu.selectedFTCDim  = '107-MASSIMO ADORNO';
        gpu.selectedFTC     = '951-ALESSANDRO AGLIATI';
    
        String ftcCode = gpu.selectedFTCDim.substring(0,gpu.selectedFTCDim.indexOf('-',0)).trim();
        String IDftcDim = [select Id from user where Z_Cod_FTC_RM__c = :ftcCode].Id;
    
        Z_Team_Azione__c tAz    = New Z_Team_Azione__c();
        Z_Team_Azione__c tAzNew = New Z_Team_Azione__c();
        
        List<Z_Team_Azione__c> LISTtAz = [Select Id, Z_Ruolo_Venditore__c, Z_Utente__c
                                        from    Z_Team_Azione__c
                                        where   Z_Progetto__c = :prg.Id limit 1];
        tAz = LISTtAz[0];
        
        tAzNew = tAz.clone(false,false);
        tAzNew.Z_Ruolo_Venditore__c = 'Team';
        tAzNew.Z_Utente__c          = IDftcDim;
        tAzNew.Z_Progetto__c        = prg.Id;
        insert tAzNew;
        
        List<Z_Team_Azione__c> ltAzNew2 = [Select   Id, Z_Ruolo_Venditore__c, Z_Utente__c
                                            from    Z_Team_Azione__c
                                            where   Z_Progetto__c = :prg.Id];
        
        gpu.findTeamAz();
        gpu.selTuttiTAz();
        gpu.salvaTeamAz();
        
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
    
        Server__c servCS = TestMethod_Data.createServerCS();
        insert servCS;
        
        //Creazione custom setting per escludere campagna privacy contatto
        TestMethod_Data.createCampaignCustomSetting();

        Emailtemplate emTempl;

        system.runAs(new User(Id=userInfo.getUserId())){
            //creazione email template
            emTempl = TestMethod_Data.createEmailTemplate('MyFakeDevName');
            insert emTempl;
        }

        //Inserimento custom setting email
        Email__c emCS = TestMethod_Data.createEmailCustomSetting();
        emCS.MailErrInvioPrivacy__c = emTempl.developerName;
        update emCS;

        //Generazione custom setting per trigger intervento_AU_Approvazione
        TestMethod_Data.createUtilityCustomSetting();

        //Creazione cliente installatore
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 1;
        insert co;
        Z_Nazione__c nation = new Z_Nazione__c();
        nation.Z_Codice__c = 'IT';
        insert nation;
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nation.Id;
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
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        acc.Z_Stato_Cliente__c = 'Attivo';
        insert acc;
        
        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nation.Id;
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
        
        user nonAdornoUser = [select Id from user where Z_Cod_FTC_RM__c != '107' and Z_Cod_FTC_RM__c != null and isActive = true limit 1];

        user AdornoUser = [select Id from user where Z_Cod_FTC_RM__c = '107' limit 1];
        user AgliatiUser = [select Id from user where Z_Cod_FTC_RM__c = '951' limit 1];
        List<opportunity> oppList = new List<Opportunity>();
        system.debug('§§§AdornoUser: '+AdornoUser);
        Opportunity oppty = TestMethod_Data.createOptyMo07(acc);
        oppty.StageName = Cost.STAGE_NAME_NEGOZIAZIONE;
        oppty.Z_Tipo_Negoziazione__c=Cost.NEGOZIAZIONE_02;
        oppty.ownerId = nonAdornoUser.Id;
        oppty.StageName               = 'Qualifica';
        oppty.Stato__c			  = 'Gara';
        oppty.Z_GGRiferimento__c = accgg.id;
        //insert oppty;
        oppList.add(oppty);

        integer year 					= date.today().year();

        Opportunity opptyCh 			= TestMethod_Data.createOptyMo07(acc);
        opptyCh.StageName 				= Cost.STAGE_NAME_VINTA;
        opptyCh.Z_Valido_dal__c 		= Date.newInstance(year, 01, 01);
        //opptyCh.Z_Val_Year_Dal__c 		= String.valueOf(Date.today().addYears(-1).Year());
        opptyCh.Z_Val_al__c 			= Date.newInstance(year, 12, 31);
        //opptyCh.Z_Val_Year_Al__c 		= String.valueOf(Date.today().addYears(1).Year());
        opptyCh.ownerId 				= AdornoUser.Id;
        opptyCh.AccountId 				= acc.id;
        opptyCh.Z_Tipo_Negoziazione__c	= Cost.NEGOZIAZIONE_02;
        opptyCh.StageName               = 'Qualifica';
        opptyCh.Stato__c				= 'Gara';
        opptyCh.Z_GGRiferimento__c = accgg.id;
        //insert opptyCh;
        oppList.add(opptyCh);
        insert oppList;

        oppty.StageName = Cost.STAGE_NAME_NEGOZIAZIONE;
        //update oppty;
        opptyCh.StageName = Cost.STAGE_NAME_NEGOZIAZIONE;
        //update opptyCh;
        update oppList;
        opptyCh.StageName = Cost.STAGE_NAME_VINTA;
        opptyCh.DataUltimoOrdine__c = Date.today();
        opptyCh.Z_ErogazioneTerminata__c = true;
        opptyCh.Z_Trattativa_Chiusa__c = true;
        update opptyCh;

        List<OpportunityTeamMember> otmList = new List<OpportunityTeamMember>();
        OpportunityTeamMember otmCh = new OpportunityTeamMember();
        otmCh.OpportunityId = opptyCh.Id;
        otmCh.UserId = AgliatiUser.Id;
        //insert otmCh;
        otmList.add(otmCh);

        system.debug('§§§Z_ErogazioneTerminata__c: '+opptyCh.Z_ErogazioneTerminata__c);
        system.debug('§§§Z_Trattativa_Chiusa__c: '+opptyCh.Z_Trattativa_Chiusa__c);
        system.debug('§§§OwnerId: '+opptyCh.OwnerId);
        system.debug('§§§StageName: '+opptyCh.StageName);
        system.debug('§§§opptyCh.Z_Valido_dal__c: '+opptyCh.Z_Valido_dal__c);
        system.debug('§§§opptyCh.Z_Val_al__c: '+opptyCh.Z_Val_al__c);
        OpportunityTeamMember otm = new OpportunityTeamMember();
        otm.OpportunityId = oppty.Id;
        otm.UserId = AdornoUser.Id;
        //insert otm;
        otmList.add(otm);
        insert otmList;

        WFCAFGUtilities.stop = false;

        //TestMethod_Data.createIncidenze();
        
        Codice_Servizi__c cs = new Codice_Servizi__c();
        cs.Name = 'CS';
        cs.Z_LowerBound_CScat__c = 100;
        cs.Z_LowerBound_CSstd__c = 999;
        cs.Z_UpperBound_CScat__c = 10000000;
        cs.Z_UpperBound_CSstd__c = 99999999;
        insert cs;
        
        System.debug('1.Number of Queries used in this apex code so far: ' + Limits.getQueries());
    }
    
    static void createLavoro(Account acc, Z_CAP__c cap, Z_Nazione__c nazione) {
        Z_Progetto__c lav = TestMethod_Data.createProgetto(acc, cap, nazione);
        insert lav;
        WFCAFGUtilities.stop = false;
        System.debug('1.Number of Queries used in this apex code so far: ' + Limits.getQueries());
    }
    
    static Account initLavoro(){
        
        Account acc = [
                SELECT Id
                FROM Account
                LIMIT 1
        ];
        
        Z_CAP__c cap = [
                SELECT Id, Name, Z_Provincia__c, Z_Localit__c
                FROM Z_CAP__c
                LIMIT 1
        ];
        
        Z_Nazione__c nazione = [
                SELECT Id, Name
                FROM Z_Nazione__c
                LIMIT 1
        ];
        
        createLavoro(acc, cap, nazione);
        
        return acc;
    }
}