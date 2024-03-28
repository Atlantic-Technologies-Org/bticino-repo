@IsTest public class Test_MergeAccountLead {

        @TestSetup
        public static void Test_MergeAccountLead() {
                WFCAFGUtilities.setStop(true);
                VariabiliStatiche.stopAccountDuplicateCheck = true;
                VariabiliStatiche.runCreazioneNominativoWeb = false;
                // Variabili utili alla creazione degli account
                Z_CAP__c cap = null;
                Z_Nazione__c nazione = null;
                Z_Codice_Oggetto__c codOgg = null;
                Codice_Servizi__c codServCS = null;



//modifica Ettore: prendo i dati dalla classe di test Test_batch_Move_ChinldsMerged per non far andare in errore il batch:

                //Creazione degli account per il batch
                cap = TestMethod_Data.createCAP();
                insert cap;
                nazione = TestMethod_Data.createNazione();
                insert nazione;
                codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
                insert codOgg;
                codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
                insert codServCS;

                list<account> accs = new list<account>();

                Account accSource = TestMethod_Data.createAccount();
                accs.add(accSource);

                Account clienteInattivo = TestMethod_Data.createAccount();
                clienteInattivo.Z_Stato_Cliente__c = 'Non Attivo';
                clienteInattivo.Z_Stato_Fatt__c = true;
                accs.add(clienteInattivo);

                /*cap = TestMethod_Data.createCAP();
                insert cap;
                nazione = TestMethod_Data.createNazione();
                insert nazione;
                codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
                insert codOgg;
                codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
                insert codServCS;*/

                Account accTarget = TestMethod_Data.createAccount();
                accTarget.Name = 'Secondo Account';
                accs.add(accTarget);

                //Creazione dell'account per mandare in catch l'execute
                /*cap = TestMethod_Data.createCAP();
                insert cap;
                nazione = TestMethod_Data.createNazione();
                insert nazione;
                codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
                insert codOgg;
                codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
                insert codServCS;*/
                Account accRef = TestMethod_Data.createAccount();
                accs.add(accRef);
                insert accs;
                //Creazione opportunity legata al source

                list<opportunity> opps = new list<opportunity>();

                Opportunity oppor = new Opportunity(Name = 'ProvaOpp', StageName = 'Qualifica', CloseDate = Date.today(), AccountId = accSource.Id);
                oppor.CloseDate= date.today().addDays(1);
                oppor.Stato__c = 'Vendita';
                opps.add(oppor);

                //Creazione del profilo e utente da assegnare a accSource
                Profile amministratore = TestMethod_Data.getProfileAdministrator();
                User ownerSource = TestMethod_Data.createUser();
                ownerSource.ProfileId = amministratore.Id;
                ownerSource.Z_Disattiva_Trigger__c = true;
                insert ownerSource;
                System.debug('user active? ' + [SELECT Id, IsActive FROM User WHERE Id = :ownerSource.Id]);

                //Assegno all'account l'owner appena creato
                accSource.OwnerId = ownerSource.Id;
                update accSource;

                //Copia di accSource per il catch
                Account copia = accSource.clone(false, true, true, true);
                insert copia;

                //Creo la Note
                Note nota = new Note();
                nota.Title = 'Nota per elenchi correlati';
                nota.ParentId = accSource.Id;
                insert nota;

                // Record per il custom settings degli elenchi correlati
                list<MergeRelatedList__c> mergeRelatedList = new list<MergeRelatedList__c>();

                MergeRelatedList__c cs = new MergeRelatedList__c();
                cs.Name = 'Opportunity';
                cs.Field__c = 'AccountId';
                cs.isHardCopy__c = false;
                System.debug('custom setting: ' + cs);
                MergeRelatedList__c cs1 = new MergeRelatedList__c();
                cs1.Name = '1#Account';
                cs1.Field__c = 'Z_Consorzio__c';
                cs1.isHardCopy__c = false;
                MergeRelatedList__c cs2 = new MergeRelatedList__c();
                cs2.Name = '2#Account';
                cs2.Field__c = 'Z_Gruppo__c';
                cs2.isHardCopy__c = false;
                MergeRelatedList__c cs3 = new MergeRelatedList__c();
                cs3.Name = '3#Account';
                cs3.Field__c = 'Z_Sede_MO__c';
                cs3.isHardCopy__c = false;
                MergeRelatedList__c cs4 = new MergeRelatedList__c();
                cs4.Name = 'Note';
                cs4.Field__c = 'ParentId';
                cs4.isHardCopy__c = true;
                mergeRelatedList.add(cs);
                mergeRelatedList.add(cs1);
                mergeRelatedList.add(cs2);
                mergeRelatedList.add(cs3);
                mergeRelatedList.add(cs4);
                insert mergeRelatedList;

                //Custom Settings Campagna del Contatto
                Campaign__c campCS = new Campaign__c();
                campCS.NomeEmail__c = 'Email';
                campCS.NomeCartaceo__c = 'CARTACEO';
                campCS.idUserAlertMail__c = UserInfo.getUserId();
                insert campCS;

                //Custom Settings per le email
                Utility__c Ut = new Utility__c(AbilitaJKCertificato__c = true);  //<--Aggiunta FLeonardo -- BICSWT-1743 07 Marzo 2024
                Ut.Email_Errori_Merge__c = 'mmarinelli@atlantic-technologies.com,escudo@atlantic-technologies.com';
                insert Ut;

                //Lista degli elenchi correlati
                List<MergeRelatedList__c> lists = MergeRelatedList__c.getAll().values();
                System.debug('lists: ' + lists);
                List<MergeRelatedList__c> listOfChilds = lists;
                System.debug('listOfChilds: ' + listOfChilds);

                //fine aggiunte Ettore
				test.startTest();
                //Lead;
                Lead l = TestMethod_Data.creaLead();
                insert l;

                //Account a1;
                /*cap = TestMethod_Data.createCAP();
                insert cap;
                nazione = TestMethod_Data.createNazione();
                insert nazione;
                codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
                insert codOgg;
                codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
                insert codServCS;*/
                Account a1 = TestMethod_Data.createAccount();
                a1.Z_IDCliente__c = '666-001';
                insert a1;

                //Added EScudo 29/05/18
                Opportunity oppty = new Opportunity(Name = 'ProvaOpp2', StageName = 'Qualifica', CloseDate = Date.today(),
                        AccountId = a1.Id, Z_scostamento1_sup__c = false);

                oppty.CloseDate= date.today().addDays(1);
                oppty.Stato__c = 'Vendita';
                opps.add(oppty);
                //Account a2;
                /*cap = TestMethod_Data.createCAP();
                insert cap;
                nazione = TestMethod_Data.createNazione();
                insert nazione;
                codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
                insert codOgg;
                codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
                insert codServCS;*/
                Account a2 = TestMethod_Data.createAccount();
                a2.Name = 'SECONDO ACCOUNT';
                a2.Z_IDCliente__c = '666-003';
                a2.OwnerId = ownerSource.Id;
                insert a2;

                Opportunity oppty2 = new Opportunity(Name = 'ProvaOpp2', StageName = 'Qualifica', CloseDate = Date.today(),
                        AccountId = a2.Id, Z_scostamento1_sup__c = false);
                oppty2.CloseDate= date.today().addDays(1);
                oppty2.Stato__c = 'Vendita';
                opps.add(oppty2);

                insert opps;

                Note nota2 = new Note();
                nota2.Title = 'Nota per elenchi correlati2';
                nota2.ParentId = a2.Id;
                insert nota2;
                //Account aDelete account da cancellare;
                /*cap = TestMethod_Data.createCAP();
                insert cap;
                nazione = TestMethod_Data.createNazione();
                insert nazione;
                codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
                insert codOgg;
                codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
                insert codServCS;*/
                Account aDelete = TestMethod_Data.createAccount();
                aDelete.Z_IDCliente__c = '667-001';
                insert aDelete;

                String IDaDelete = aDelete.Id;
                delete aDelete;
                //Lead da cancellare lDelete;
                Lead lDelete = TestMethod_Data.creaLead();
                insert lDelete;
                String IDlDelete = lDelete.Id;
                delete lDelete;


                // Creazione RecordType

                //Account Con Anagrafica non valida
                /*cap = TestMethod_Data.createCAP();
                insert cap;
                nazione = TestMethod_Data.createNazione();
                insert nazione;
                codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
                insert codOgg;
                codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
                insert codServCS;*/
                Account aAnagraficaNonValida = TestMethod_Data.createAccount();
                aAnagraficaNonValida.Name = 'NonValido';
                insert aAnagraficaNonValida;

                // Merge Mapping primicipale Account-Lead

                list<Merge_Mapping__c> mms = new list<Merge_Mapping__c>();

                Merge_Mapping__c merg40 = new Merge_Mapping__c();merg40.Name = 'Z_MacroCat__c';
                merg40.Nome_Lead__c = 'Z_Macrocategoria__c';merg40.Visibile__c = true;
                merg40.Selezionabile__c = true;merg40.Campo_Principale__c = '';
                merg40.Campo_Vincente__c = '';merg40.Attivo__c = true;
                merg40.Tipo__c = 'PICKLIST';merg40.Ordine__c = 80;mms.add(merg40);

                Merge_Mapping__c merg36 = new Merge_Mapping__c();merg36.Name = 'Name';
                merg36.Nome_Lead__c = 'Company';merg36.Visibile__c = true;merg36.Selezionabile__c = true;
                merg36.Campo_Principale__c = '';merg36.Campo_Vincente__c = '';merg36.Attivo__c = true;
                merg36.Tipo__c = 'STRING';merg36.Ordine__c = 40;mms.add( merg36);

                Merge_Mapping__c merg51 = new Merge_Mapping__c();merg51.Name = 'Z_Stato_Fatt__c';
                merg51.Nome_Lead__c = '';merg51.Visibile__c = true;merg51.Selezionabile__c = false;
                merg51.Campo_Principale__c = '';merg51.Campo_Vincente__c = '';merg51.Attivo__c = true;
                merg51.Tipo__c = 'BOOLEAN';merg51.Ordine__c = 200;mms.add( merg51);

                Merge_Mapping__c merg5 = new Merge_Mapping__c();merg5.Name = 'BillingCountry';
                merg5.Nome_Lead__c = 'Country';merg5.Visibile__c = false;merg5.Selezionabile__c = false;
                merg5.Campo_Principale__c = 'BillingAddressFull__c';merg5.Campo_Vincente__c = '';merg5.Attivo__c = true;
                merg5.Tipo__c = 'STRING';merg5.Ordine__c = 10000;mms.add( merg5);

                /*Merge_Mapping__c merg42 = new Merge_Mapping__c(Name = 'Z_Caccia_grossa__c',
                        Nome_Lead__c = '',
                        Visibile__c = true,
                        Selezionabile__c = false,
                        Campo_Principale__c = '',
                        Campo_Vincente__c = 'MAX',
                        Attivo__c = true,
                        Tipo__c = 'BOOLEAN',
                        Ordine__c = 110);
                mms.add( merg42);*/

                Merge_Mapping__c merg61 = new Merge_Mapping__c();merg61.Name = 'Z_Punteggio_MHPro__c';
                merg61.Nome_Lead__c = '';merg61.Visibile__c = true;merg61.Selezionabile__c = false;
                merg61.Campo_Principale__c = '';merg61.Campo_Vincente__c = 'SUM';merg61.Attivo__c = true;
                merg61.Tipo__c = 'DOUBLE';merg61.Ordine__c = 390;mms.add( merg61);

                Merge_Mapping__c merg38 = new Merge_Mapping__c();merg38.Name = 'Z_Region__c';
                merg38.Nome_Lead__c = 'Z_Region__c';merg38.Visibile__c = false;merg38.Selezionabile__c = false;
                merg38.Campo_Principale__c = 'BillingAddressFull__c';merg38.Campo_Vincente__c = '';merg38.Attivo__c = true;
                merg38.Tipo__c = 'STRING';merg38.Ordine__c = 60;mms.add( merg38);

                Merge_Mapping__c merg1 = new Merge_Mapping__c();merg1.Name = 'ADSF__BillingValidated__c';
                merg1.Nome_Lead__c = 'ADSF__AddressValidated__c';merg1.Visibile__c = false;merg1.Selezionabile__c = false;
                merg1.Campo_Principale__c = 'BillingAddressFull__c';merg1.Campo_Vincente__c = '';merg1.Attivo__c = true;
                merg1.Tipo__c = 'BOOLEAN';merg1.Ordine__c = 10000;mms.add( merg1);

                Merge_Mapping__c merg2 = new Merge_Mapping__c();merg2.Name = 'ADSF__HouseNumber__c';
                merg2.Nome_Lead__c = 'ADSF__HouseNumber__c';merg2.Visibile__c = false;merg2.Selezionabile__c = false;
                merg2.Campo_Principale__c = 'BillingAddressFull__c';merg2.Campo_Vincente__c = '';merg2.Attivo__c = true;
                merg2.Tipo__c = 'STRING';merg2.Ordine__c = 10000;mms.add( merg2);

                Merge_Mapping__c merg3 = new Merge_Mapping__c();merg3.Name = 'ADSF__Validation_Status__c';
                merg3.Nome_Lead__c = 'ADSF__Validation_Status__c';merg3.Visibile__c = false;merg3.Selezionabile__c = false;
                merg3.Campo_Principale__c = 'BillingAddressFull__c';merg3.Campo_Vincente__c = '';merg3.Attivo__c = true;
                merg3.Tipo__c = 'PICKLIST';merg3.Ordine__c = 10000;mms.add( merg3);

                Merge_Mapping__c merg4 = new Merge_Mapping__c();merg4.Name = 'BillingCity';merg4.Nome_Lead__c = 'City';
                merg4.Visibile__c = false;merg4.Selezionabile__c = false;merg4.Campo_Principale__c = 'BillingAddressFull__c';
                merg4.Campo_Vincente__c = '';merg4.Attivo__c = true;merg4.Tipo__c = 'STRING';merg4.Ordine__c = 10000;mms.add( merg4);

                Merge_Mapping__c merg6 = new Merge_Mapping__c();merg6.Name = 'BillingPostalCode';
                merg6.Nome_Lead__c = 'PostalCode';merg6.Visibile__c = false;merg6.Selezionabile__c = false;
                merg6.Campo_Principale__c = 'BillingAddressFull__c';merg6.Campo_Vincente__c = '';merg6.Attivo__c = true;
                merg6.Tipo__c = 'STRING';merg6.Ordine__c = 10000;mms.add( merg6);

                Merge_Mapping__c merg7 = new Merge_Mapping__c();merg7.Name = 'BillingState';
                merg7.Nome_Lead__c = 'State';merg7.Visibile__c = false;merg7.Selezionabile__c = false;
                merg7.Campo_Principale__c = 'BillingAddressFull__c';merg7.Campo_Vincente__c = '';merg7.Attivo__c = true;
                merg7.Tipo__c = 'STRING';merg7.Ordine__c = 10000;mms.add( merg7);

                Merge_Mapping__c merg8 = new Merge_Mapping__c();merg8.Name = 'BillingStreet';merg8.Nome_Lead__c = 'Street';
                merg8.Visibile__c = false;merg8.Selezionabile__c = false;merg8.Campo_Principale__c = 'BillingAddressFull__c';
                merg8.Campo_Vincente__c = '';merg8.Attivo__c = true;merg8.Tipo__c = 'TEXTAREA';merg8.Ordine__c = 10000;mms.add( merg8);

                Merge_Mapping__c merg37 = new Merge_Mapping__c();merg37.Name = 'BillingAddressFull__c';
                merg37.Nome_Lead__c = 'Z_Address_Full__c';merg37.Visibile__c = true;merg37.Selezionabile__c = true;
                merg37.Campo_Principale__c = 'BillingAddressFull__c';merg37.Campo_Vincente__c = '';merg37.Attivo__c = true;
                merg37.Tipo__c = 'FORMULA';merg37.Ordine__c = 50;mms.add( merg37);

                Merge_Mapping__c merg33 = new Merge_Mapping__c();merg33.Name = 'Z_Territori_Non_Attivo__c';
                merg33.Nome_Lead__c = '';merg33.Visibile__c = false;merg33.Selezionabile__c = false;
                merg33.Campo_Principale__c = 'BillingAddressFull__c';merg33.Campo_Vincente__c = '';merg33.Attivo__c = true;
                merg33.Tipo__c = 'STRING';merg33.Ordine__c = 10000;mms.add( merg33);

                //Aggiunto per testare le date
                Merge_Mapping__c merg41 = new Merge_Mapping__c();merg41.Name = 'Z_MN_LastImport__c';
                merg41.Nome_Lead__c = '';merg41.Visibile__c = true;merg41.Selezionabile__c = true;
                merg41.Campo_Principale__c = '';merg41.Campo_Vincente__c = '';merg41.Attivo__c = true;
                merg41.Tipo__c = 'DATE';merg41.Ordine__c = 10000;mms.add( merg41);

                Merge_Mapping__c merg43 = new Merge_Mapping__c();merg43.Name = 'Z_NumeroContratti__c';
                merg43.Nome_Lead__c = '';merg43.Visibile__c = true;
                merg43.Selezionabile__c = false;merg43.Campo_Principale__c = '';
                merg43.Campo_Vincente__c = '';merg43.Attivo__c = true;
                merg43.Tipo__c = 'INTEGER';merg43.Ordine__c = 500;mms.add( merg43);

                insert mms;


                //Mapping Lead-Contact per la creazione del contatto

                list<MergeLeadContact__c> mlcs = new list<MergeLeadContact__c>();

                MergeLeadContact__c mAccLead1 = new MergeLeadContact__c();mAccLead1.Name = 'City';mAccLead1.NomeContact__c = 'MailingCity';mAccLead1.Ordine__c = 40;mAccLead1.Tipo__c = 'STRING';mAccLead1.Attivo__c = true;mlcs.add( mAccLead1);
                MergeLeadContact__c mAccLead2 = new MergeLeadContact__c();mAccLead2.Name = 'Country';mAccLead2.NomeContact__c = 'MailingCountry';mAccLead2.Ordine__c = 50;mAccLead2.Tipo__c = 'STRING';mAccLead2.Attivo__c = true;mlcs.add( mAccLead2);
                MergeLeadContact__c mAccLead3 = new MergeLeadContact__c();mAccLead3.Name = 'Email';mAccLead3.NomeContact__c = 'Email';mAccLead3.Ordine__c = 30;mAccLead3.Tipo__c = 'EMAIL';mAccLead3.Attivo__c = true;mlcs.add( mAccLead3);
                MergeLeadContact__c mAccLead4 = new MergeLeadContact__c();mAccLead4.Name = 'FirstName';mAccLead4.NomeContact__c = 'FirstName';mAccLead4.Ordine__c = 20;mAccLead4.Tipo__c = 'TEXT';mAccLead4.Attivo__c = true;mlcs.add( mAccLead4);
                MergeLeadContact__c mAccLead5 = new MergeLeadContact__c();mAccLead5.Name = 'LastName';mAccLead5.NomeContact__c = 'LastName';mAccLead5.Ordine__c = 10;mAccLead5.Tipo__c = 'TEXT';mAccLead5.Attivo__c = true;mlcs.add( mAccLead5);
                MergeLeadContact__c mAccLead6 = new MergeLeadContact__c();mAccLead6.Name = 'PostalCode';mAccLead6.NomeContact__c = 'MailingPostalCode';mAccLead6.Ordine__c = 60;mAccLead6.Tipo__c = 'STRING';mAccLead6.Attivo__c = true;mlcs.add( mAccLead6);
                MergeLeadContact__c mAccLead7 = new MergeLeadContact__c();mAccLead7.Name = 'State';mAccLead7.NomeContact__c = 'MailingState';mAccLead7.Ordine__c = 70;mAccLead7.Tipo__c = 'STRING';mAccLead7.Attivo__c = true;mlcs.add( mAccLead7);
                MergeLeadContact__c mAccLead8 = new MergeLeadContact__c();mAccLead8.Name = 'Street';mAccLead8.NomeContact__c = 'MailingStreet';mAccLead8.Ordine__c = 80;mAccLead8.Tipo__c = 'STRING';mAccLead8.Attivo__c = true;mlcs.add( mAccLead8);
                MergeLeadContact__c mAccLead9 = new MergeLeadContact__c();mAccLead9.Name = 'Z_Cellulare_Contatto__c';mAccLead9.NomeContact__c = 'Z_Cellulare__c';mAccLead9.Ordine__c = 90;mAccLead9.Tipo__c = 'PHONE';mAccLead9.Attivo__c = true;mlcs.add( mAccLead9);
                MergeLeadContact__c mAccLead10 = new MergeLeadContact__c();mAccLead10.Name = 'Z_Fax_Contatto__c';mAccLead10.NomeContact__c = 'Z_Fax__c';mAccLead10.Ordine__c = 100;mAccLead10.Tipo__c = 'PHONE';mAccLead10.Attivo__c = true;mlcs.add( mAccLead10);
                MergeLeadContact__c mAccLead11 = new MergeLeadContact__c();mAccLead11.Name = 'Z_Macrocategoria__c';mAccLead11.NomeContact__c = 'Z_MacroCat__c';mAccLead11.Ordine__c = 150;mAccLead11.Tipo__c = 'PICKLIST';mAccLead11.Attivo__c = false;mlcs.add( mAccLead11);
                MergeLeadContact__c mAccLead12 = new MergeLeadContact__c();mAccLead12.Name = 'Z_Mansione__c';mAccLead12.NomeContact__c = 'Z_Ruolo__c';mAccLead12.Ordine__c = 160;mAccLead12.Tipo__c = 'PICKLIST';mAccLead12.Attivo__c = false;mlcs.add( mAccLead12);
                MergeLeadContact__c mAccLead13 = new MergeLeadContact__c();mAccLead13.Name = 'Z_Privacy__c';mAccLead13.NomeContact__c = 'Z_Privacy__c';mAccLead13.Ordine__c = 110;mAccLead13.Tipo__c = 'PICKLIST';mAccLead13.Attivo__c = true;mlcs.add( mAccLead13);
                MergeLeadContact__c mAccLead14 = new MergeLeadContact__c();mAccLead14.Name = 'Z_Privacy_InfoTerzi__c';mAccLead14.NomeContact__c = 'Z_Privacy_InfoTerzi__c';mAccLead14.Ordine__c = 120;mAccLead14.Tipo__c = 'PICKLIST';mAccLead14.Attivo__c = true;mlcs.add( mAccLead14);
                MergeLeadContact__c mAccLead15 = new MergeLeadContact__c();mAccLead15.Name = 'Z_PrivacyPubblicita__c';mAccLead15.NomeContact__c = 'Z_PrivacyPubblicita__c';mAccLead15.Ordine__c = 130;mAccLead15.Tipo__c = 'PICKLIST';mAccLead15.Attivo__c = true;mlcs.add( mAccLead15);
                MergeLeadContact__c mAccLead16 = new MergeLeadContact__c();mAccLead16.Name = 'Z_Telefono_Contatto__c';mAccLead16.NomeContact__c = 'Z_Telefono__c';mAccLead16.Ordine__c = 140;mAccLead16.Tipo__c = 'PHONE';mAccLead16.Attivo__c = true;mlcs.add( mAccLead16);

                insert mlcs;
				test.stopTest();
        }
        @IsTest
        public static void Test_MergeAccountLead2() {
                test.startTest();
                WFCAFGUtilities.setStop(true);
                VariabiliStatiche.stopAccountDuplicateCheck = true;
                VariabiliStatiche.runCreazioneNominativoWeb = false;
            GestioneParcoClienti__c gpc = new GestioneParcoClienti__c(flag_disattiva_trigger_e_reg_conv__c = true);
            insert gpc;
                Map<String, Merge_Mapping__c> MappaConfig = Merge_Mapping__c.getAll();
                Merge_Mapping__c merg5 = MappaConfig.get('BillingCountry');
                Account a1 = [SELECT Id FROM Account WHERE Z_IDCliente__c = '666-001' LIMIT 1];
                Account a2 = [SELECT Id FROM Account WHERE Z_IDCliente__c = '666-003' LIMIT 1];
                Account aAnagraficaNonValida = [SELECT Id FROM Account WHERE Name = 'nonValido' LIMIT 1];

                Lead l = [SELECT Id FROM Lead LIMIT 1];
                MergeAccountLead query = new MergeAccountLead();

                a1 = query.QueryAccount(a1.Id);
                a2 = query.QueryAccount(a2.Id);
                l = query.QueryLead(l.Id);
                aAnagraficaNonValida = query.QueryAccount(aAnagraficaNonValida .Id);
                // inserimento dell'anagrafica non valida per l'account con Anagrafica non valida
                RecordType aRecordType = TestMethod_Data.getRecType_AnagWEA();
                String AnagNonValidaId = aRecordType.Id;
                aAnagraficaNonValida.KYC_FatturatoPotenziale__c = 1;
                aAnagraficaNonValida.RecordTypeId = AnagNonValidaId;
                update aAnagraficaNonValida;

                // inserimento di date per verificare la bontà del codice nelle date
                a1.Z_MN_LastImport__c = Date.today();
                update a1;
                a2.Z_MN_LastImport__c = Date.today();
                update a2;



                //CONTROLLI PRELIMINARI
                WFCAFGUtilities.setStop(true);
                // Oggetti non trovati
                Account aDelete = query.QueryAccount(a1.Id);
                Lead lDelete = query.QueryLead(l.Id);
                lDelete = query.QueryLeadContact(l.Id);

                // Primo parametro nullo
                PageReference pageRef = Page.MergeAccountLeadPage;
                Test.setCurrentPage(pageRef);
                MergeAccountLead mal = new MergeAccountLead();
                ApexPages.currentPage().getParameters().put('acc1', null);
                ApexPages.currentPage().getParameters().put('acc2', null);
                ApexPages.currentPage().getParameters().put('leadId', null);
                mal = new MergeAccountLead();

                // Secondo parametro Nullo
                ApexPages.currentPage().getParameters().put('acc1', 'mela');
                ApexPages.currentPage().getParameters().put('acc2', null);
                ApexPages.currentPage().getParameters().put('leadId', null);
                mal = new MergeAccountLead();

                // Troppi parametri
                ApexPages.currentPage().getParameters().put('acc1', 'mela');
                ApexPages.currentPage().getParameters().put('acc2', 't');
                ApexPages.currentPage().getParameters().put('leadId', 'g');
                mal = new MergeAccountLead();

                // CONTROLLI SUI TIPI DI RECORD
                // Il primo non è un cliente
                ApexPages.currentPage().getParameters().put('acc1', l.Id);
                ApexPages.currentPage().getParameters().put('acc2', a1.Id);
                ApexPages.currentPage().getParameters().put('leadId', null);
                mal = new MergeAccountLead();

                // Il secondo non è ne un lead ne un cliente
                ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', merg5.Id);
                ApexPages.currentPage().getParameters().put('leadId', null);
                mal = new MergeAccountLead();

                ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', null);
                ApexPages.currentPage().getParameters().put('leadId', merg5.Id);
                mal = new MergeAccountLead();

                // Secondo parametro a2: a1= a2
                Test.setCurrentPage(pageRef);
                ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', a1.Id);
                ApexPages.currentPage().getParameters().put('leadId', null);
                mal = new MergeAccountLead();
                Test.stopTest();
                // Secondo parametro = l
                /*ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', null);
                ApexPages.currentPage().getParameters().put('leadId', l.Id);
                mal = new MergeAccountLead();

                // ErroreAnagrafica
                ApexPages.currentPage().getParameters().put('acc1', aAnagraficaNonValida.Id);
                ApexPages.currentPage().getParameters().put('acc2', a2.Id);
                ApexPages.currentPage().getParameters().put('leadId', null);
                mal = new MergeAccountLead();

                //Controllo Fatturabilità e profilo non abilitato
                UserPermission__c userPermission = UserPermission__c.getInstance();
                UserPermission__c userPer = new UserPermission__c();
                userPer.Anagrafica_WEA_Estero__c = false;
                userPer.Anagrafica_WEA_IT__c = false;
                userPer.Z_AnnullaODS__c = false;
                // Ettore, 15/02/16 commento questi campi che danno errore in deploy (non ci sono in production):
                // userPer.Z_CreaImpNoMH__c = false;
                //userPer.Z_CreaImpMH__c = false;
                userPer.ProductFamiliesEditable__c = '';
                userPer.Z_BypassDisattivaTrigger__c = false;
                userPer.Merge_Clienti_Fatt__c = false;
                userPer.Merge_Crea_Caso__c = true;
                userPer.ModificaMargineGrp__c = false;
                userPer.ModificaMarginePrevSist__c = false;
                userPer.ModificaScontoGrp__c = false;
                userPer.ModificaScontoPrevSist__c = false;
                userPer.Modifica_SN__c = false;
                userPer.Ruoli_WEA_Estero__c = '';
                userPer.Ruoli_WEA_IT__c = '';
                insert userPer;
                a1.Z_Stato_Fatt__c = false;
                update a1;
                ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', a2.Id);
                ApexPages.currentPage().getParameters().put('leadId', null);
                mal = new MergeAccountLead();

                // Secondo parametro = a2 // macrocategoria su a1
                a1.Z_Stato_Fatt__c = true;
                a1.Z_MacroCat__c = 'CAT';
                update a1;
                a2.Z_Stato_Fatt__c = true;
                a2.Z_MacroCat__c = 'CFI';
                update a2;
                ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', a2.Id);
                ApexPages.currentPage().getParameters().put('leadId', null);
                mal = new MergeAccountLead();

                // Secondo parametro = a2 // macrocategoria su a2
                a1.Z_Stato_Fatt__c = true;
                a1.Z_MacroCat__c = 'CFI';
                update a1;
                a2.Z_Stato_Fatt__c = true;
                a2.Z_MacroCat__c = 'CAT';
                update a2;
                ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', a2.Id);
                ApexPages.currentPage().getParameters().put('leadId', null);

                mal = new MergeAccountLead();
                System.debug('#### principale ' + mal.principale);

                mal.getListContacts();
                mal.DeduplicaContatti();

                // Secondo parametro = l // errore macrocategoria su a1
                a1.Z_Stato_Fatt__c = true;
                a1.Z_MacroCat__c = 'CFI';
                update a1;
                l.Z_Macrocategoria__c = 'GG';
                update l;
                ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', null);
                ApexPages.currentPage().getParameters().put('leadId', l.Id);
                mal = new MergeAccountLead();

                //Nazionalità a1
                a1.Z_Stato_Fatt__c = true;
                a1.Z_MacroCat__c = 'CFI';
                a1.BillingCountry = 'FR';
                update a1;
                l.Z_Macrocategoria__c = 'CFI';
                update l;
                ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', null);
                ApexPages.currentPage().getParameters().put('leadId', l.Id);
                mal = new MergeAccountLead();

                //Nazionalità l
                a1.Z_Stato_Fatt__c = true;
                a1.Z_MacroCat__c = 'CFI';
                a1.BillingCountry = 'IT';
                update a1;
                l.Z_Macrocategoria__c = 'CFI';
                l.Country = 'FR';
                update l;
                ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', null);
                ApexPages.currentPage().getParameters().put('leadId', l.Id);
                mal = new MergeAccountLead();

                //Nazionalità a2
                a1.Z_Stato_Fatt__c = true;
                a1.Z_MacroCat__c = 'CFI';
                a1.BillingCountry = 'IT';
                update a1;
                a2.Z_Stato_Fatt__c = true;
                a2.Z_MacroCat__c = 'CFI';
                a2.BillingCountry = 'FR';
                update a2;
                l.Z_Macrocategoria__c = 'CFI';
                l.Country = 'IT';
                update l;
                ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                ApexPages.currentPage().getParameters().put('acc2', a2.Id);
                ApexPages.currentPage().getParameters().put('leadId', null);

                mal = new MergeAccountLead();*/



        }
        @IsTest public static void Test_MergeAccountLead3() {
                Test.startTest();
                User noTriggersUser = [SELECT Id FROM User WHERE Z_Disattiva_Trigger__c = TRUE AND IsActive = TRUE LIMIT 1];
                System.runAs(noTriggersUser) {
                    GestioneParcoClienti__c gpc = new GestioneParcoClienti__c(flag_disattiva_trigger_e_reg_conv__c = true);
                    insert gpc;
                        WFCAFGUtilities.setStop(true);
                        VariabiliStatiche.stopAccountDuplicateCheck = true;
                        VariabiliStatiche.runCreazioneNominativoWeb = false;
                        Map<String, Merge_Mapping__c> MappaConfig = Merge_Mapping__c.getAll();
                        Merge_Mapping__c merg5 = MappaConfig.get('BillingCountry');
                        Account a1 = [SELECT Id, Z_Macrocategoria__c, Z_NumeroContratti__c FROM Account WHERE Z_IDCliente__c = '666-001' LIMIT 1];
                        System.debug('°§°§°§ a1.Z_Macrocategoria__c: ' + a1.Z_Macrocategoria__c);
                        Account a2 = [SELECT Id FROM Account WHERE Z_IDCliente__c = '666-003' LIMIT 1];
                        Account aAnagraficaNonValida = [SELECT Id FROM Account WHERE Name = 'nonValido' LIMIT 1];
                        Lead l = [SELECT Id, Z_Macrocategoria__c FROM Lead LIMIT 1];
                        // inserimento dell'anagrafica non valida per l'account con Anagrafica non valida
                        RecordType aRecordType = TestMethod_Data.getRecType_AnagWEA();
                        String AnagNonValidaId = aRecordType.Id;
                        aAnagraficaNonValida.KYC_FatturatoPotenziale__c = 1;
                        aAnagraficaNonValida.RecordTypeId = AnagNonValidaId;
                        update aAnagraficaNonValida;

                        // inserimento di date per verificare la bontà del codice nelle date


                        a1.Z_MN_LastImport__c = Date.today();
                        update a1;
                        a2.Z_MN_LastImport__c = Date.today();
                        update a2;
                        Account inattivo = [SELECT Id FROM Account WHERE Z_Stato_Cliente__c = 'Non Attivo'];

                        //Stato
                        /*
                        a1.Z_Stato_Fatt__c = true;
                        a1.Z_MacroCat__c = 'CFI';
                        a1.BillingCountry = 'IT';
                        a1.Z_Stato_Cliente__c = 'Non Attivo';
                        update a1;
                        */
                        a2.Z_Stato_Fatt__c = true;
                        a2.Z_MacroCat__c = 'CFI';
                        a2.BillingCountry = 'IT';
                        update a2;
                        l.Z_Macrocategoria__c = 'CFI';
                        l.Country = 'IT';
                        update l;

                        MergeAccountLead mal = new MergeAccountLead();
                        PageReference pageRef = Page.MergeAccountLeadPage;
                        //primo cliente non attivo non attivo
                        ApexPages.currentPage().getParameters().put('acc1', inattivo.Id);
                        ApexPages.currentPage().getParameters().put('acc2', a2.Id);
                        ApexPages.currentPage().getParameters().put('leadId', null);
                        mal = new MergeAccountLead();
                        // secondo cliente non attivo
                        ApexPages.currentPage().getParameters().put('acc1', a2.Id);
                        ApexPages.currentPage().getParameters().put('acc2', inattivo.Id);
                        ApexPages.currentPage().getParameters().put('leadId', null);
                        mal = new MergeAccountLead();
                        // primo con il lead
                        ApexPages.currentPage().getParameters().put('acc1', inattivo.Id);
                        ApexPages.currentPage().getParameters().put('acc2', null);
                        ApexPages.currentPage().getParameters().put('leadId', l.Id);
                        mal = new MergeAccountLead();
                        // FINE CONTROLLI PRELIMINARI
                        /*
                        a1.Z_Stato_Cliente__c = 'Attivo';
                        update a1;
                        */

                        //account e lead
                        ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                        ApexPages.currentPage().getParameters().put('acc2', null);
                        ApexPages.currentPage().getParameters().put('leadId', l.Id);
                        mal = new MergeAccountLead();

                        //account e account entrambi fatturabili
                        ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                        ApexPages.currentPage().getParameters().put('acc2', a2.Id);
                        ApexPages.currentPage().getParameters().put('leadId', null);
                        mal = new MergeAccountLead();


                        // account e account il primo fatturabile il secondo no lo user profile deve essere abilitato
                        UserPermission__c userPermission1 = UserPermission__c.getInstance();
                        UserPermission__c userPer1 = new UserPermission__c();
                        userPer1.Anagrafica_WEA_Estero__c = false;
                        userPer1.Anagrafica_WEA_IT__c = false;
                        userPer1.Z_AnnullaODS__c = false;
                        // Ettore, 15/02/16 commento questi campi che danno errore in deploy (non ci sono in production):
                        //userPer.Z_CreaImpNoMH__c = false;
                        //userPer.Z_CreaImpMH__c = false;
                        userPer1.ProductFamiliesEditable__c = '';
                        userPer1.Z_BypassDisattivaTrigger__c = false;
                        userPer1.Merge_Clienti_Fatt__c = true;
                        userPer1.Merge_Crea_Caso__c = true;
                        userPer1.ModificaMargineGrp__c = false;
                        userPer1.ModificaMarginePrevSist__c = false;
                        userPer1.ModificaScontoGrp__c = false;
                        userPer1.ModificaScontoPrevSist__c = false;
                        userPer1.Modifica_SN__c = false;
                        userPer1.Ruoli_WEA_Estero__c = '';
                        userPer1.Ruoli_WEA_IT__c = '';
                        insert userPer1;
                        a1.Z_Stato_Fatt__c = false;
                        update a1;

                        MergeAccountLead abilitato = new MergeAccountLead();
                        ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                        ApexPages.currentPage().getParameters().put('acc2', a2.Id);
                        ApexPages.currentPage().getParameters().put('leadId', null);
                        abilitato = new MergeAccountLead();

                        // account e account il primo non fatturabile il secondo si lo user profile deve essere abilitato
                        ApexPages.currentPage().getParameters().put('acc1', a2.Id);
                        ApexPages.currentPage().getParameters().put('acc2', a1.Id);
                        ApexPages.currentPage().getParameters().put('leadId', null);
                        abilitato = new MergeAccountLead();

                        //campi SUM e MAX
                        ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                        ApexPages.currentPage().getParameters().put('acc2', a2.Id);
                        ApexPages.currentPage().getParameters().put('leadId', null);
                        abilitato = new MergeAccountLead();

                        // OPERATIVITA' UTENTE
                        //ACCOUNT E LEAD
                        System.debug('a1.Z_Macrocategoria__c: ' + a1.Z_Macrocategoria__c + '   l.Z_Macrocategoria__c: ' + l.Z_Macrocategoria__c);
                        a1.Z_Macrocategoria__c = 'CFI';
                        a1.Z_MacroCat__c = 'CFI';
                        a1.BillingCountry = 'IT';
                        a1.Z_NumeroContratti__c = 1;
                        update a1;
                        System.debug('a1.Z_Macrocategoria__c: ' + a1.Z_Macrocategoria__c + '   l.Z_Macrocategoria__c: ' + l.Z_Macrocategoria__c);
                        pageRef = Page.MergeAccountLeadPage;
                        Test.setCurrentPage(pageRef);
                        ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                        ApexPages.currentPage().getParameters().put('acc2', null);
                        ApexPages.currentPage().getParameters().put('leadId', l.Id);
                        MergeAccountLead operativita = new MergeAccountLead();
                        // ChangeOption Account - Lead
                        operativita.ChangeOption();
                        // SalvaAccount Account - Lead
                        operativita.SalvaAccount();
                        // GoToAccountAccount - Lead
                        pageRef = operativita.GoToAccount();


                        // ACCOUNT E ACCOUNT
                        pageRef = Page.MergeAccountLeadPage;
                        Test.setCurrentPage(pageRef);
                        //query = new MergeAccountLead();
                        //a1 = query.QueryAccount(a1.Id);
                        //a2 = query.QueryAccount(a2.Id);
                        Test.stopTest();
                        /*ApexPages.currentPage().getParameters().put('acc1', a2.Id);
                        ApexPages.currentPage().getParameters().put('acc2', a1.Id);
                        ApexPages.currentPage().getParameters().put('leadId', null);
                        operativita = new MergeAccountLead();
                        operativita.ChangeOption();

                        ApexPages.currentPage().getParameters().put('acc1', a1.Id);
                        ApexPages.currentPage().getParameters().put('acc2', a2.Id);
                        ApexPages.currentPage().getParameters().put('leadId', null);
                        operativita = new MergeAccountLead();
                        operativita.ChangeOption();
                        operativita.SalvaAccount();*/

                        //FINE DEI TEST


                }
        }

        @isTest
        public static void coverMore(){//Stesso Owner
            ID gpcID = [select id from GestioneParcoClienti__c].id;
            GestioneParcoClienti__c gpc = new GestioneParcoClienti__c(id=gpcID);
                Z_CAP__c cap = null;
                Z_Nazione__c nazione = null;
                Z_Codice_Oggetto__c codOgg = null;
                Codice_Servizi__c codServCS = null;

                cap = TestMethod_Data.createCAP();
                insert cap;
                nazione = TestMethod_Data.createNazione();
                insert nazione;
                codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
                insert codOgg;
                codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
                insert codServCS;

                list<account> accs = new list<account>();

                Account acc1 = TestMethod_Data.createAccount();
                acc1.name='Account1';
                acc1.Z_Stato_Fatt__c = true;
                acc1.Z_MacroCat__c = 'ST';
                accs.add(acc1);

                Account acc2 = TestMethod_Data.createAccount();
                acc2.name='Account2';
                acc2.Z_Stato_Fatt__c = true;
                acc2.Z_MacroCat__c = 'ST';
                accs.add(acc2);

                test.startTest();
                insert accs;

                System.debug('SLantini::acc1 '+ acc1.Id);
                System.debug('SLantini::acc2 '+ acc2.Id);

                PageReference pageRef = Page.MergeAccountLeadPage;
                Test.setCurrentPage(pageRef);
                ApexPages.currentPage().getParameters().put('acc1', acc1.Id);
                ApexPages.currentPage().getParameters().put('acc2', acc2.Id);
                ApexPages.currentPage().getParameters().put('leadId', null);
                MergeAccountLead mal = new MergeAccountLead();

                mal.getListContacts();
                mal.DeduplicaContatti();
                mal.checkEsic();

                test.stopTest();
        }

    @testSetup
    public static void setupData(){
        GestioneParcoClienti__c gpc = new GestioneParcoClienti__c(flag_disattiva_trigger_e_reg_conv__c = true);
        insert gpc;
    }
}