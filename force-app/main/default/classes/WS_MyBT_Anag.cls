/**
*   Autore:         Ramona Tocchella
*   Data creazione: 02/05/2016
*   Descrizione:    Restituisce al portale MyBticino le anagrafiche presenti in BIC
*                   utilizzando l'id del record - Utilizzato dal portale Mybticino
*   Classe di Test: Test_WS_MyBT_Anag             
**/

global class WS_MyBT_Anag {

    webservice static List<Anagrafica> SearchAnag(List<String> listRecId){
        
        List<Anagrafica> listAnag = new List<Anagrafica>();
        
        try{
            
            //Controllo che la lista non sia vuota
            if(listRecId==null || listRecId.isEmpty()){
                
                //Messaggio di errore               
                Anagrafica ag = new Anagrafica();
                setError(ag,'-1','Nessun dato di input');
                listAnag.add(ag);
                
            }else{

                Set<String> setAccId = new Set<String>();
                Set<String> setConId = new Set<String>();
                Set<String> setLeaId = new Set<String>();
                
                sObject sObj;
                
                for(String rec: listRecId){
                    
                    Id tmpId;
                    
                    try{
                        
                        tmpId = (Id) rec;
                    
                    }catch(Exception e){
                        
                        Anagrafica ag = new Anagrafica();
                        setError(ag,'9','ID SF non valido');
                        ag.recId = rec;
                        listAnag.add(ag);
                        
                        continue;
                    }
                        
                    sObj = tmpId.getSObjectType().newSObject();
                    
                    if(sObj instanceof Account) //L'id fa riferimento ad un account
                        setAccId.add(tmpId);
                    else
                        if(sObj instanceof Contact) //L'id fa riferimento ad un contatto
                            setConId.add(tmpId);
                    else
                        if(sObj instanceof Lead)    //L'id fa riferimento ad un lead
                            setLeaId.add(tmpId);
                    else{
                            //Tipo di dato non previsto
                            Anagrafica ag = new Anagrafica();
                            //ag.err = new Error(9,'ID SF non valido');
                            setError(ag,'9','ID SF non valido');
                            ag.recId = rec;
                            listAnag.add(ag);
                            
                    }
                    
                } //for(String rec:
                
                if(!setAccId.isEmpty()){
                    
                    List<Account> listAcc = [select id, Name, BillingStreet, ADSF__HOUSENUMBER__C, BillingCity, BillingState,
                                                    BillingPostalCode, BillingCountry, Phone, Fax, Z_Posta_Elettronica__c, Z_Stato_Cliente__c,
                                                    Z_Indirizzo_Fatturazione__c, Z_CAP_Fatturazione__c, Z_Ragione_Sociale_Fatturazione__c, Z_Localita_Fatturazione__c,
                                                    Z_Provincia_Fatturazione__c, Z_CAP_Sede_Legale__c, Z_Indirizzo_sede_legale__c, Z_Localita_sede_legale__c, Z_Provincia_sede_legale__c,
                                                    Z_Ragione_Sociale_sede_legale__c, Z_MacroCat__c, Z_Stato_Fatt__c,
                                                    Z_Freschezza__c, Z_Colore__c, Z_Sentiment__c, Z_Partita_IVA__c,
                                                    Z_Punteggio_MHPro__c, Z_Punteggio__c, Z_Stato_MHPro__c, Z_Stato_MHWeb__c,
                                                    Z_Classe_MyHome__c, Z_Classe_MHPro__c, Z_Liberatoria__c
                                            from Account
                                            where id in :setAccId
                                            and isdeleted = false];
                    
                    
                    //Salvataggio in struttura dati da restituire
                    for(Account acc: listAcc){
                        
                        Anagrafica ag = new Anagrafica();
                        populateAccount(ag,acc);
                        
                        listAnag.add(ag);
                        
                        setAccId.remove(acc.Id);
                    }
                    
                    //Verifico la presenza di record non più esistenti/cancellati
                    detectMissingRecords(listAnag, setAccId);
                    
                }
                
                //if(!listConId.isEmpty()){
                if(!setConId.isEmpty()){
                     
                    
                    List<Contact> listCon = [select id, FirstName, LastName, Z_Cellulare__c,Email,Z_Stato_Nominativo__c,Z_RichiestaCanc__c,
                    									Z_Telefono__c, MobilePhone, Z_Email__c, Phone,Z_MobilePhone_Norm__c,
                    									Z_Privacy__c, Z_PrivacyPubblicita__c,Z_Portali_Speciali__c, Z_Newsletter__c,
                                                    Account.id, Account.Name, Account.BillingStreet, Account.ADSF__HOUSENUMBER__C, Account.BillingCity, 
                                                    Account.BillingState,Account.BillingPostalCode, Account.BillingCountry, Account.Phone, Account.Fax, 
                                                    Account.Z_Posta_Elettronica__c, Account.Z_Stato_Cliente__c,
                                                    Account.Z_Indirizzo_Fatturazione__c, Account.Z_CAP_Fatturazione__c, 
                                                    Account.Z_Ragione_Sociale_Fatturazione__c, Account.Z_Localita_Fatturazione__c,
                                                    Account.Z_Provincia_Fatturazione__c, Account.Z_CAP_Sede_Legale__c, 
                                                    Account.Z_Indirizzo_sede_legale__c, Account.Z_Localita_sede_legale__c, 
                                                    Account.Z_Provincia_sede_legale__c, Account.Z_Ragione_Sociale_sede_legale__c, 
                                                    Account.Z_MacroCat__c, Account.Z_Stato_Fatt__c,
                                                    Account.Z_Freschezza__c, Account.Z_Colore__c, Account.Z_Sentiment__c, Account.Z_Partita_IVA__c,
                                                    Account.Z_Punteggio_MHPro__c, Account.Z_Punteggio__c, Account.Z_Stato_MHPro__c, Account.Z_Stato_MHWeb__c,
                                                    Account.Z_Classe_MyHome__c, Account.Z_Classe_MHPro__c, Account.Z_Liberatoria__c
                                            from Contact
                                            where id in :setConId];
                    
                    //Salvataggio in struttura dati da restituire
                    for(Contact con: listCon){
                        
                        Anagrafica ag = new Anagrafica();
                        
                        populateContact(ag,con);
                        listAnag.add(ag);
                        setConId.remove(con.Id);
                    }
                    
                    //Verifico la presenza di record non più esistenti/cancellati
                    detectMissingRecords(listAnag, setConId);
                }
                
                //if(!listLeaId.isEmpty()){
                if(!setLeaId.isEmpty()){
                    
                    List<Lead> listLea = [select id, FirstName, LastName, Company,
                                            Street, ADSF__HouseNumber__c, City, State,
                                            PostalCode, Country, Z_Telefono_Contatto__c, Z_Cellulare_Contatto__c, Z_Email__c,
                                            isConverted, ConvertedAccountId, ConvertedContactId, Z_Privacy__c, Z_PrivacyPubblicita__c, Z_Newsletter__c
                                            from Lead
                                            where id in :setLeaId];         
                    
                    //Salvataggio in struttura dati da restituire
                    for(Lead lea: listLea){
                        
                        Anagrafica ag = new Anagrafica();
                        
                        populateLead(ag,lea);
                        listAnag.add(ag);
                        setLeaId.remove(lea.Id);
                    }
                    
                    //Verifico la presenza di record non più esistenti/cancellati
                    detectMissingRecords(listAnag, setLeaId);
                }
                
            } //else if(listRecId==null ||
        
        }catch(Exception e){
            
            listAnag.clear();
            Anagrafica ag = new Anagrafica();
            setError(ag,'-1','Errore '+e.getMessage());
            listAnag.add(ag);
        }
        
        return listAnag;
    }
    
    static void populateAccount(Anagrafica ag, Account acc){
        
        ag.recId = acc.Id;
        
        if(acc.Z_Stato_Cliente__c==Cost.cliAttivo){
        
            ag.ID_ACC           = acc.Id;
            ag.NOME_ACC         = acc.Name;
            ag.INDIRIZZO_ACC    = acc.BillingStreet;
            ag.CIVICO_ACC       = acc.ADSF__HOUSENUMBER__C;
            ag.COMUNE_ACC       = acc.BillingCity;
            ag.PROVINCIA_ACC    = acc.BillingState;
            ag.CAP_ACC          = acc.BillingPostalCode;
            ag.NAZIONE_ACC      = acc.BillingCountry;
            
            ag.TELEFONO_ACC     = acc.Phone;
            ag.FAX_ACC          = acc.Fax;
            ag.EMAIL_ACC        = acc.Z_Posta_Elettronica__c;
            ag.MACROCAT_ACC		= acc.Z_MacroCat__c;
            ag.NON_FATTURABILE_ACC	= acc.Z_Stato_Fatt__c;
            
            ag.RAG_SEDE_LEG_ACC		= acc.Z_Ragione_Sociale_sede_legale__c;
            ag.IND_SEDE_LEG_ACC		= acc.Z_Indirizzo_sede_legale__c;
            ag.LOC_SEDE_LEG_ACC		= acc.Z_Localita_sede_legale__c;
            ag.PROV_SEDE_LEG_ACC	= acc.Z_Provincia_sede_legale__c;
            ag.CAP_SEDE_LEG_ACC		= acc.Z_CAP_Sede_Legale__c;
            
            ag.RAG_FATTURA_ACC		= acc.Z_Ragione_Sociale_Fatturazione__c;
            ag.IND_FATTURA_ACC		= acc.Z_Indirizzo_Fatturazione__c;
            ag.CAP_FATTURA_ACC		= acc.Z_CAP_Fatturazione__c;
            ag.LOC_FATTURA_ACC		= acc.Z_Localita_Fatturazione__c;
            ag.PROV_FATTURA_ACC		= acc.Z_Provincia_Fatturazione__c;
            
            ag.FRESCHEZZA_ACC		= acc.Z_Freschezza__c;
            ag.COLORE_ACC			= acc.Z_Colore__c;
            ag.SENTIMENT_ACC		= acc.Z_Sentiment__c;
            ag.PIVA_ACC				= acc.Z_Partita_IVA__c;
            
            ag.PUNTEGGIO_MHPRO_ACC	= acc.Z_Punteggio_MHPro__c;
            ag.PUNTEGGIO_MHWEB_ACC	= acc.Z_Punteggio__c;
            ag.STATO_MHPRO_ACC		= acc.Z_Stato_MHPro__c;
            ag.STATO_MHWEB_ACC		= acc.Z_Stato_MHWeb__c;
            ag.CLASSE_MHPRO_ACC		= acc.Z_Classe_MyHome__c;
            ag.CLASSE_MHWEB_ACC		= acc.Z_Classe_MHPro__c;
            ag.LIBERATORIA_MHPRO_ACC= acc.Z_Liberatoria__c;
            
            
                                                 
                        
            setError(ag,'0', Cost.WS_Valid_Code);
        }else
            setError(ag,'6',Cost.WS_Account_NotActive); 
    }
    
    static void populateContact(Anagrafica ag, Contact con){
        
        ag.recId = con.Id;
        
        if(con.Z_Stato_Nominativo__c==Cost.cliAttivo){
            
            if(!con.Z_RichiestaCanc__c){
                
                ag.ID_CON           = con.Id;
                ag.NOME_CON         = con.FirstName;
                ag.COGNOME_CON      = con.LastName;
                
                ag.CELL_CON         = con.MobilePhone;
                ag.EMAIL_CON        = con.Email;                              
                ag.TELEFONO_CON		= con.Phone;
                
                ag.CELL_CC_CON		= con.Z_MobilePhone_Norm__c;
				ag.EMAIL_CC_CON		= con.Z_Email__c;
                ag.TELEFONO_CC_CON	= con.Z_Cellulare__c;
                
                ag.PRIVACY_CON		= con.Z_Privacy__c;
                ag.PRIVACY_PUBB_CON	= con.Z_PrivacyPubblicita__c;
                ag.PORTALI_INVITO_CON	= con.Z_Portali_Speciali__c;
                
                ag.NEWSLETTER_CON	= con.Z_Newsletter__c;
                
                ag.ID_ACC           = con.Account.Id;
                ag.NOME_ACC         = con.Account.Name;
                ag.INDIRIZZO_ACC    = con.Account.BillingStreet;
                ag.CIVICO_ACC       = con.Account.ADSF__HOUSENUMBER__C;
                ag.COMUNE_ACC       = con.Account.BillingCity;
                ag.PROVINCIA_ACC    = con.Account.BillingState;
                ag.CAP_ACC          = con.Account.BillingPostalCode;
                ag.NAZIONE_ACC      = con.Account.BillingCountry;
                
                ag.TELEFONO_ACC     = con.Account.Phone;
                ag.FAX_ACC          = con.Account.Fax;
                ag.EMAIL_ACC        = con.Account.Z_Posta_Elettronica__c;
                
                ag.MACROCAT_ACC		= con.Account.Z_MacroCat__c;
                ag.NON_FATTURABILE_ACC	= con.Account.Z_Stato_Fatt__c;
            
	            ag.RAG_SEDE_LEG_ACC		= con.Account.Z_Ragione_Sociale_sede_legale__c;
	            ag.IND_SEDE_LEG_ACC		= con.Account.Z_Indirizzo_sede_legale__c;
	            ag.LOC_SEDE_LEG_ACC		= con.Account.Z_Localita_sede_legale__c;
	            ag.PROV_SEDE_LEG_ACC	= con.Account.Z_Provincia_sede_legale__c;
	            ag.CAP_SEDE_LEG_ACC		= con.Account.Z_CAP_Sede_Legale__c;
	            
	            ag.RAG_FATTURA_ACC		= con.Account.Z_Ragione_Sociale_Fatturazione__c;
	            ag.IND_FATTURA_ACC		= con.Account.Z_Indirizzo_Fatturazione__c;
	            ag.CAP_FATTURA_ACC		= con.Account.Z_CAP_Fatturazione__c;
	            ag.LOC_FATTURA_ACC		= con.Account.Z_Localita_Fatturazione__c;
	            ag.PROV_FATTURA_ACC		= con.Account.Z_Provincia_Fatturazione__c;
                
                ag.FRESCHEZZA_ACC		= con.Account.Z_Freschezza__c;
            	ag.COLORE_ACC			= con.Account.Z_Colore__c;
            	ag.SENTIMENT_ACC		= con.Account.Z_Sentiment__c;
            	ag.PIVA_ACC				= con.Account.Z_Partita_IVA__c;  
            	
            	ag.PUNTEGGIO_MHPRO_ACC	= con.Account.Z_Punteggio_MHPro__c;
	            ag.PUNTEGGIO_MHWEB_ACC	= con.Account.Z_Punteggio__c;
	            ag.STATO_MHPRO_ACC		= con.Account.Z_Stato_MHPro__c;
	            ag.STATO_MHWEB_ACC		= con.Account.Z_Stato_MHWeb__c;
	            ag.CLASSE_MHPRO_ACC		= con.Account.Z_Classe_MyHome__c;
	            ag.CLASSE_MHWEB_ACC		= con.Account.Z_Classe_MHPro__c;
	            ag.LIBERATORIA_MHPRO_ACC= con.Account.Z_Liberatoria__c;
                
                setError(ag,'0', Cost.WS_Valid_Code);
                
            }else
                setError(ag,'1', 'Richiesta cancellazione');
        }else
            setError(ag,'6','Contatto non attivo');
    
    }
    
    static void populateLead(Anagrafica ag, Lead lea){
        
        ag.recId            = lea.Id;
        
        ag.ID_LEA           = lea.Id;
        ag.NOME_LEA         = lea.FirstName;
        ag.COGNOME_LEA      = lea.LastName;
        ag.AZIENDA_LEA      = lea.Company;
        
        ag.INDIRIZZO_LEA    = lea.Street;
        ag.CIVICO_LEA       = lea.ADSF__HouseNumber__c;
        ag.COMUNE_LEA       = lea.City;
        ag.PROVINCIA_LEA    = lea.State;
        ag.CAP_LEA          = lea.PostalCode;
        ag.NAZIONE_LEA      = lea.Country;
        
        ag.TELEFONO_LEA     = lea.Z_Telefono_Contatto__c;
        ag.CELL_LEA         = lea.Z_Cellulare_Contatto__c;
        ag.EMAIL_LEA        = lea.Z_Email__c;
        
        ag.ISCONVERTED_LEA  = lea.IsConverted;
        ag.CONV_ACC_ID      = lea.ConvertedAccountId;
        ag.CONV_CON_ID      = lea.ConvertedContactId;
        
        ag.NEWSLETTER_LEA	= lea.Z_Newsletter__c;
        
        setError(ag,'0', Cost.WS_Valid_Code);
    }
    
    static void detectMissingRecords(List<Anagrafica> listAnag, Set<String> setRecId){
        
        system.debug('$$$ setRecId '+setRecId);
        for(String recId: setRecId){
                        
            Anagrafica ag = new Anagrafica();
            setError(ag,'1',Cost.WS_Rec_Not_Found);
            ag.recId = recId;
            listAnag.add(ag);
        }
        
    }
    
    static void setError(Anagrafica ag, String code, String descr){
        
        ag.Code_error = code;
        ag.Desc_error = descr;
    }
    
    global class Anagrafica{

        webservice String   Code_error;
        webservice String   Desc_error;
        webservice String   RecId;

        webservice String ID_ACC;
        
        webservice String NOME_ACC;
        webservice String INDIRIZZO_ACC;
        webservice String CIVICO_ACC;
        webservice String COMUNE_ACC;
        webservice String PROVINCIA_ACC;
        webservice String CAP_ACC;
        webservice String NAZIONE_ACC;
        
        webservice String TELEFONO_ACC;
        webservice String FAX_ACC;
        webservice String EMAIL_ACC;
        
        webservice String ID_CON;
        
        webservice String NOME_CON;
        webservice String COGNOME_CON;
        webservice String CELL_CON;
        webservice String EMAIL_CON;
        
        webservice String TELEFONO_CON;
        webservice String CELL_CC_CON;
        webservice String EMAIL_CC_CON;
        webservice String TELEFONO_CC_CON;
        
        webservice String PRIVACY_CON;
        webservice String PRIVACY_PUBB_CON;
        webservice String PORTALI_INVITO_CON;
        
        webservice String NEWSLETTER_CON;
        
        webservice String ID_LEA;
        
        webservice String NOME_LEA;
        webservice String COGNOME_LEA;
        webservice String AZIENDA_LEA;
        
        webservice String INDIRIZZO_LEA;
        webservice String CIVICO_LEA;
        webservice String COMUNE_LEA;
        webservice String PROVINCIA_LEA;
        webservice String CAP_LEA;
        webservice String NAZIONE_LEA;
        
        webservice String TELEFONO_LEA;
        webservice String CELL_LEA;
        webservice String EMAIL_LEA;
        
        webservice boolean ISCONVERTED_LEA;
        webservice Id CONV_ACC_ID;
        webservice Id CONV_CON_ID;
        
        webservice String NEWSLETTER_LEA;
        
        webservice String RAG_SEDE_LEG_ACC;
        webservice String IND_SEDE_LEG_ACC;
        webservice String LOC_SEDE_LEG_ACC;
        webservice String PROV_SEDE_LEG_ACC;
        webservice String CAP_SEDE_LEG_ACC;
            
            
        webservice String RAG_FATTURA_ACC;
        webservice String IND_FATTURA_ACC;
        webservice String CAP_FATTURA_ACC;
        webservice String LOC_FATTURA_ACC;
        webservice String PROV_FATTURA_ACC;
        
        webservice String MACROCAT_ACC;
        webservice boolean NON_FATTURABILE_ACC;
        
        webservice String FRESCHEZZA_ACC;
        webservice String COLORE_ACC;
        webservice String SENTIMENT_ACC;
        webservice String PIVA_ACC;
        
        webservice Decimal PUNTEGGIO_MHPRO_ACC;
        webservice Decimal PUNTEGGIO_MHWEB_ACC;
        webservice String  STATO_MHPRO_ACC;
        webservice String  STATO_MHWEB_ACC;
        webservice String  CLASSE_MHPRO_ACC;
        webservice String  CLASSE_MHWEB_ACC;
        webservice Boolean LIBERATORIA_MHPRO_ACC;

    }
}