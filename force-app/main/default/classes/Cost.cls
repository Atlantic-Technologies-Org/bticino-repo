/**
* Emanuele Martini
* Data: 4 Marzo 2009
**/
global class Cost {

    global static Blob  pageRefContent{get;set;}
    private static Cost singleton;
    
    private Cost() {
            MDN = [ SELECT      Z_Codice__c, Name, Z_Canale__c
                    FROM        Z_MDN__c
                    WHERE       RecordTypeId=:Cost.RECORD_TYPE_MDN
                    ORDER BY    Z_Codice__c ];
    }

    public static Cost get() {
        if (singleton == null) {
            singleton = new Cost();
        }
        return singleton;
    }

    //Ramona/Andrea 12/05/2015
    public static User currentUser {
        get{
            if (currentUser == null){
                currentUser = [SELECT   id, email
                                FROM    User
                                WHERE   id = :userInfo.getUserId()];
            }
            return currentUser;
        }
    }

    //24/09/2019:Slantini: aggiunti valori picklist Selezione_Modulo__c - 25144 - ODS Terziario
    public static final String ModuloOspedaliero = 'Modulo Ospedaliero';
    public static final String ModuloHotel = 'Modulo Hotel';
    
    //29/04/2021: Ramona: Aggiunti valori picklist Selezione_Modulo__c
    public static final String ModuloOspedalieroRinnovo = 'Rinnovo Modulo Ospedaliero';
    public static final String ModuloHotelRinnovo = 'Rinnovo Modulo Hotel';

    //13/01/2016:RRotatori: IAM_CATEGORIA_PRIVATI__c
    public static String  CAT_CFI = 'CFI';

    //09/01/2015:ABorsani: creata
    public static String IDClienteBT = '9999-000';

    //07/04/2015:ABorsani:partita iva CAT Mixnet
    public static String PivaMixnet = 'IT03725310969';

    // user e password dell'admin
    // usato per il parco clienti
    // per l'inserimento in UserTerritory
    public static final String USER_ADMIN = 'bic-batch-user@bticino.it';
    public static final String PASSWORD_ADMIN = 'bic-batch-09';

    // Id dei tipi record Product2
    public static final String RECORD_TYPE_MACROFAMIGLIA = '012200000009R8CAAU';
    public static final String RECORD_TYPE_SQUADRA = '012200000009R8DAAU';
    public static final String RECORD_TYPE_GRUPPO = '012200000009R8EAAU';
    public static final String RECORD_TYPE_SOTTOGRUPPO = '012200000009R8FAAU';
    public static final String RECORD_TYPE_ARTICOLO = '012200000009R8GAAU';

    // Id tipi di record tabella Z_MDN__c
    public static final String RECORD_TYPE_MDN = '012200000009YQlAAM';
    public static final String RECORD_TYPE_MDR = '012200000009YQmAAM';

    // Id tipi di record tabella Account
    public static final String RECORD_TYPE_AMM = '012200000009YPd';// Amministrazione
    public static final String RECORD_TYPE_CAB = '012200000009YPY';// Creazione Anagrafica Base
    public static final String RECORD_TYPE_NC = '012200000009YPa';// Creazione/Modifica eSIC
    public static final String RECORD_TYPE_DEC = '012200000009YPZ';// Spostamento destinazione SIC
    public static final String RECORD_TYPE_RIC = '012200000009YPc';// Riclassifica eSIC
    // Id marchi
    public static final String MARCHIO_BT = 'a0x200000001lPRAAY';
    public static final String MARCHIO_LG = 'a0x200000001lPPAAY';
    public static final String MARCHIO_CM = 'a0x200000001lPQAAY';
    public static final String MARCHIO_EDM = 'a0x200000001lPNAAY';
    public static final String MARCHIO_ZUC = 'a0x200000001lPSAAY';

    // Codici provenienza
    public static final String GALYLEO = '1';
    public static final String MY_HOME = '2';
    public static final String SALESFORCE = '4';
    public static final String FILE_EXT = '5';
    public static final String PORTALE_PROF = '8';
    public static final String WEBCAT = '10';

    // Macrocategorie-categorie Z_Marchio_Account__c
    //17/03/2010:ABorsani:Aggiunto categorie CAT e 814
    public static final Map<String,String> CATANDMACROCAT =
    new Map<String,String>{ 'DIP - DIPENDENTI' => 'DIP - DIPENDENTI',
                                '000 - NESSUNA CATEGORIA' => '000 - NESSUNA MACRO CATEGORIA',
                                '406 - ARCHITETTI' => 'AR - ARCHITETTI',
                                '250 - INDUSTRIE GENERICHE' => 'EU - ENTI E UTENTI',
                                '300 - IMPRESE EDILI' => 'EU - ENTI E UTENTI',
                                '401 - IMMOBILIARI E FACILITY MANAGEMENT' => 'EU - ENTI E UTENTI',
                                '403 - GLOBAL SERVICE E GRANDI IMPIANTISTI' => 'EU - ENTI E UTENTI',
                                '504 - ENEL DCI' => 'EU - ENTI E UTENTI',
                                '600 - TURISMO_SPETTACOLO' => 'EU - ENTI E UTENTI',
                                '700 - SANITA\'' => 'EU - ENTI E UTENTI',
                                '750 - GRANDE DISTRIBUZIONE(FdV)' => 'EU - ENTI E UTENTI',
                                '800 - POSTE E TELECOMUNICAZIONI' => 'EU - ENTI E UTENTI',
                                '810 - FERROVIE E TRASPORTI' => 'EU - ENTI E UTENTI',
                                '814 - VARIE' => 'VAR - DIVERSI DA GG-IQ-RIV-ST-EU',
                                '820 - BANCHE_FINANZIARIE_ASSICURAZIONI' => 'EU - ENTI E UTENTI',
                                '830 - FORZE ARMATE' => 'EU - ENTI E UTENTI',
                                '846 - UNIVERSITA\' - SCUOLE' => 'EU - ENTI E UTENTI',
                                '847 - PROFESSORI/DOCENTI' => 'EU - ENTI E UTENTI',
                                '848 - STUDENTI' => 'EU - ENTI E UTENTI',
                                '850 - ENTI DELLO STATO' => 'EU - ENTI E UTENTI',
                                '902 - ORDINE DEGLI INGEGNERI' => 'EU - ENTI E UTENTI',
                                '903 - COLLEGIO PERITI INDUSTRIALI' => 'EU - ENTI E UTENTI',
                                '950 - ENERGIE RINNOVABILI' => 'EU - ENTI E UTENTI',
                                '960 - POWER (GENERAZIONE)' => 'EU - ENTI E UTENTI',
                                '970 - ALTRO TERZIARIO' => 'EU - ENTI E UTENTI',
                                '980 - PETROLIFERO' => 'EU - ENTI E UTENTI',
                                'GG - GROSSISTI CLASSIFICATI' => 'GG - GROSSISTI',
                                'CGG - CONSORZI GROSSISTI' => 'GG - GROSSISTI',
                                '100 - INSTALLATORI GENERICI' => 'IQ - INSTALLATORI/QUADRISTI',
                                '108 - INSTALLATORI SPECIALISTI' => 'IQ - INSTALLATORI/QUADRISTI',
                                '150 - COSTRUTTORI QUADRI DISTRIB.COMANDO' => 'IQ - INSTALLATORI/QUADRISTI',
                                '200 - OEM E INDUSTRIE GENERICHE' => 'IQ - INSTALLATORI/QUADRISTI',
                                'RIV - RIVENDITORE' => 'RIV - RIVENDITORI',
                                'ALI - ALIMENTARI' => 'GD - GRANDE DISTRIBUZIONE',
                                'CAA - CENTRALE ACQUISTI ALIMENTARE' => 'GD - GRANDE DISTRIBUZIONE',
                                'CAS - CENTRALE ACQUISTI SPECIALIZZATO' => 'GD - GRANDE DISTRIBUZIONE',
                                'CAT - CENTRO ASSISTENZA TECNICA' => 'CAT - CENTRI ASSISTENZA TECNICA',
                                'ELE - ELETTRONICA' => 'GD - GRANDE DISTRIBUZIONE',
                                'FER - FERRAMENTA' => 'GD - GRANDE DISTRIBUZIONE',
                                'MER - MERCATONE' => 'GD - GRANDE DISTRIBUZIONE',
                                'SPE - SPECIALIZZATO' => 'GD - GRANDE DISTRIBUZIONE',
                                '400 - SOC. INGEGNERIA liv. NAZIONALE/INT.' => 'ST - STUDI TECNICI',
                                '402 - STUDI DI PROGETTAZ. IMPIANTISTICA' => 'ST - STUDI TECNICI',
                                '405 - STUDI DI ARCHITETTURA' => 'ST - STUDI TECNICI',
                                '900 - SEMINARI' => 'ST - STUDI TECNICI',
                                '901 - ORDINI PROF.GeometriArchitetti Op.Leader' => 'ST - STUDI TECNICI'
                            };

    // 08.10.2010: Alberto - aggiunta costanti per inserimento Cliente
    public static final String MACROCATEGORIA_IQ = 'IQ - INSTALLATORI/QUADRISTI';
    public static final String MACROCATEGORIA_GG = 'GG - GROSSISTI';

    // Flag operazione
    public static final String FLAG_I = 'I';
    public static final String FLAG_M = 'M';
    public static final String FLAG_A = 'A';

    // Stati Z_WF_Record__c
    public static final String RECORD_APPROVATO = 'Approvato';
    public static final String RECORD_IN_ATTESA = 'In attesa';
    public static final String RECORD_RIFIUTATO = 'Rifiutato';

    // Stati Z_WF_File__c
    public static final String FILE_ELABORATO = 'Elaborato';
    public static final String FILE_IN_ELABORAZIONE = 'In elaborazione';
    public static final String FILE_IN_ATTESA = 'In attesa';

    // Oggetti in Z_Codice_Oggetto__c
    public static final String OGGETTO_CLIENTE = 'Cliente';

    // Macrocategorie
    public static final String MACROCAT_000 = '000';
    public static final String MACROCAT_AR = 'AR';
    public static final String MACROCAT_DIP = 'DIP';
    public static final String MACROCAT_EU = 'EU';
    public static final String MACROCAT_DIY = 'DIY';
    public static final String MACROCAT_GG = 'GG';
    public static final String MACROCAT_IQ = 'IQ';
    public static final String MACROCAT_RIV = 'RIV';
    public static final String MACROCAT_ST = 'ST';
    public static final String MACROCAT_CAT = 'CAT'; // 20/07/2011:ABorsani: aggiunta costante
    public static final String MACROCAT_AGE = 'AGE'; // 06/09/2011:ABorsani: aggiunta costante
    public static final String MACROCAT_CFI = 'CFI'; // 27/06/2014:ABorsani: aggiunta costante

    // Inizio ruolo RM e FTC
    public static final String FTC_STARTS_WITH = 'FTC-';
    public static final String RM_STARTS_WITH = 'RM-';
    public static final String RVM_STARTS_WITH = 'RVM-';
    public static final String RV_STARTS_WITH = 'RV';
    public static final String RVM_LIKE_QUERY = 'RVM-%';
    public static final String MKO_STARTS_WITH = 'MKO';
    public static final Set<String> VERTICAL_ROLES = new Set<String>{'PR', 'GI', 'IN', 'RE'};

    //Ramona 06.07.11
    public static final String COO_STARTS_WITH = 'COO-';
    //06/2018:Escudo commentata per CRM-1073: nuova org vendita
    //public static final String COS_STARTS_WITH = 'COS-';

    // Inizio o nomi territori
    public static final String DIY_REGION_STARTS_WITH = 'DIY';
    public static final String REGION_STARTS_WITH = 'R';
    public static final String FOREIGN_STARTS_WITH = 'Est';

    //04/03/2011:ABorsani: definita costante per regione estero
    public static final String regionEstero = 'ESTERO';

    // Prefisso nomi Listini
    public static final String LISTINO_RR = 'RR-';
    public static final String LISTINO_GG = 'GG-';
    //04/06/2012:ABorsani: creata variabile
    public static final String LISTINO_AT = 'AT-';

    //03/06/2011:ABorsani: aggiunta costante
    public static final String Bticino_PIVA='IT10991860155';

    //06/06/2011:ABorsani: aggiunte costanti messaggi Web Service
    public static final String WS_Rec_Not_Found       = 'Record NON trovato';
    public static final String WS_Error_DB            = 'Error DB';
    public static final String WS_Valid_Code          = 'Codice Valido';
    public static final String WS_Account_NotActive   = 'Cliente non attivo';
    public static final String WS_NotMyHomeClub       = 'Codice non presente MyHome Club';
    public static final String WS_TransferOK          = 'Transfer OK';
    public static final String WS_UpdateOK            = 'Update OK';
    public static final String WS_NotValidVersion     = 'Versione Non Valida';
    public static final String WS_Account_NotFound    = 'Cliente inesistente';
    public static final String WS_MissingCodiceIstat  = 'Codice Istat non presente';

    //Info opportunità
    //30/03/2010:ABorsani: rinominato costante da STAGE_CHIUSA a STAGE_ANNULLATA
    //12/05/2011:ABorsani: aggiunta costante STAGE_REVOCATA_EURO
    //13/06/2011:ABorsani: aggiunta costante STAGE_NON_APPROVATA
    public static final String STAGE_NAME_BOZZA = 'Bozza';
    public static final String STAGE_PROPOSTA = 'Proposta';
    public static final String STAGE_NAME_VINTA = 'Chiusa Vinta';
    public static final String STAGE_NAME_CHIUSA = 'Chiusa';
    //Roberto 15/4/2021
    public static final String STAGE_NAME_CHIUSA_PERSA = 'Chiusa Persa';
    public static final String STAGE_NAME_CHIUSA_TICKET = 'Chiusa da ticket';
    public static final String STAGE_ANNULLATA = 'Annullata';
    public static final String STAGE_NON_APPROVATA = 'Non Approvata';
    public static final String STAGE_NAME_NEGOZIAZIONE = 'Negoziazione';
    public static final String STAGE_REVOCATA = 'Revocata';
    public static final String STAGE_REVOCATA_EURO = 'Revocata €';
    public static final String CANALE_SELLIN = 'Sell in';
    public static final String CANALE_SELLOUT = 'Sell out';

    //COSTANTI TRATTATIVE
    public static final String TRATT_FASE_NEGOZ     = '03';
    public static final String TRATTATIVA_REVOCATA  = '06';
    public static final String TRATTATIVA_CHIUSA    = '07';
    public static final String TRATTATIVA_ANNULLATA = '08';

    //09/11/2010:ABorsani:stato Nota Spese
    public static final String NS_STAGE_BOZZA         = 'Bozza';
    public static final String NS_STAGE_MODIFICARE    = 'Da Modificare';
    //22/05/2013:ABorsani: aggiunte costanti
    public static final String NS_STAGE_InApprAmm     = 'In approvazione Amm.';
    public static final String NS_STAGE_APPROVATA     = 'Approvata';

    // 20/05/2010:ABorsani: etichetta bottone erogazione MO per CM e CF
    public static final String BtnErogMO_CM = 'Crea codice MO';
    public static final String BtnErogMO_CF = 'Invia ordine';

    //13/07/2010:ABorsani: etichetta per modalità recupero trattative One-Shot
    public static final String modRecuperoMO = 'MO';
    public static final String modRecuperoNC = 'NC';
    //25/02/2011:ABorsani: aggiunta gestione modalità fattura passiva
    public static final String modRecuperoFP = 'FP';

    //Valori campo Famiglia/Articolo
    public static final String FAMIGLIA = 'Famiglia';
    public static final String ARTICOLO = 'Articolo';
    public static final String PREVENTIVO = 'Preventivo';

    //Stato opportunità
    public static final String IN_APPROVAZIONE = 'In approvazione';
    public static final String APPROVATA = 'Approvata';
    public static final String RIFIUTATA = 'Rifiutata';

    // Record Type opportunità
    public static final String RT_ChiusaVinta_CG = '012200000009ZfLAAU';

    // Tabella di controllo Z_MDN__c
    public static final String APPROVAZIONE_MDN_01 = '01';
    public static final String APPROVAZIONE_MDN_02 = '02';
    public final List<Z_MDN__c> MDN;

    // Codici MDN
    public static final String NEGOZIAZIONE_01 = '01';     //Consorzi e gruppi
    public static final String NEGOZIAZIONE_02 = '02';     //Promozioni sul venduto
    public static final String NEGOZIAZIONE_03 = '03';     //Promozioni di periodo
    public static final String NEGOZIAZIONE_04 = '04';     //Extra su ordine
    public static final String NEGOZIAZIONE_05 = '05';     //Continuativa sell out
    public static final String NEGOZIAZIONE_06 = '06';     //Spot su ordine Cumulato
    public static final String NEGOZIAZIONE_07 = '07';     //Spot su ordine Cotto e mangiato
    public static final String NEGOZIAZIONE_08 = '08';     //Spot a recupero su cliente finale
    public static final String NEGOZIAZIONE_09 = '09';     //CS
    //08/11/2012:Aborsani: creata costante
    public static final String NEGOZIAZIONE_10 = '10';     // CS SO: creata da richiesta preventivo
    //27/09/2016:ABorsani:aggiunte
    public static final String NEGOZIAZIONE_11 = '11';
    public static final String NEGOZIAZIONE_12 = '12';


    // Transfer Order
    public static final String TRATTATIVA_TO = 'TO';  // Trattativa Transfer Order
    public static final String TRATTATIVA_TM = 'TM';  // Trattativa Mista
    public static final String TRATTATIVA_TS = 'TS';  // Trattativa Standard
    public static final String IS_RIGA_MDN_TO ='Si';  // Valore del flag sulla singola riga MDN

    // MDR
    public static final String MR01 = 'Materiale Omaggio';
    public static final String MR02 = 'Nota di credito';
    public static final String MR03 = 'Fattura Passiva';
    public static final String MR04 = 'Extrasconto su ordine';
    public static final String MR05 = 'Prezzo Netto';
    public static final String MR06 = 'Sconto Merce';

    //12/11/2010:ABorsani: costanti attività
    public static final String TASK_STAGE_COMPLETATA ='Completata';
    public static final String TASK_CONF_FATT_TRATT ='conferma fatturato trattativa';

    //29/07/2011:ABorsani: aggiunta costante per
    //                     trigger modulo intervento - modulo amministrativo
    public static final String ContoAmmAltro = 'Altro';

    //23/08/2011:ABorsani: costanti per trigger event_bi_creaIntervento
    public static final String IntervInGaranzia = 'Si';
    public static final String evtIntervTec ='Intervento';
    public static final String evtMessaInServiz ='Messa in Servizio';
    public static final String evtIndispCAT = 'Indisponibilita CAT';

    //02/04/2012:ABorsani: creata per creazione evento cat da tkt
    public static final String evtRT_DevName_EventoCAT = 'Partner';

    //31/08/2011:ABorsani: costanti stato ordine
    public static final String ORD_STAGE_BOZZA        ='Bozza';
    public static final String ORD_STAGE_APERTO       ='Aperto';
    public static final String ORD_STAGE_InAPPROVAZIONE ='In Approvazione';
    public static final String ORD_STAGE_APPROVATO    ='Approvato';
    public static final String ORD_STAGE_RIFIUTATO    ='Rifiutato';
    public static final String ORD_STAGE_CHIUSO       ='Chiuso';

    //22/05/2012:ABorsani: aggiunta variabile "Approvato da rendere" e "Approvato da Chiudere"
    public static final String ORD_STAGE_APPROV_REND      = 'Approvato da rendere';
    public static final String ORD_STAGE_APPROV_CHIUD     = 'Approvato da chiudere';
    public static final String ORD_RtDevName_Sostituzione = 'SOSTITUZIONE';

    public static final String AggFatCat_STAGE_CONGELATO  ='Congelato';

    public static final String FatMensCat_STAGE_Aperta = 'Aperta';
    public static final String FatMensCat_STAGE_AttesaDoc ='In attesa documentazione';
    public static final String FatMensCat_STAGE_DocIncompl='Documentazione Incompleta';
    public static final String FatMensCat_STAGE_Chiuso    ='Chiuso';

    public static final String ModInt_STAGE_BOZZA = 'Bozza';
    public static final String ModInt_STAGE_APERTO ='Aperto';
    public static final String ModInt_STAGE_RIFIUTATO = 'Rifiutato';
    //22/05/2012:ABorsani: aggiunta variabile "Chiuso" e "Chiuso Fuori Garanzia"
    public static final String ModInt_STAGE_CHIUSO_FG     = 'Chiuso fuori garanzia';
    public static final String ModInt_STAGE_APPROVATO     = 'Approvato';
    public static final String ModInt_STAGE_CHIUSO        = 'Chiuso';
    public static final String ModInt_STAGE_Prefatturabile = 'Pre-fatturabile';
    public static final String ModInt_STAGE_PreFatturato = 'Pre-Fatturato';

    public static final String ModInt_RtName_Analogico = 'Analogico';
    public static final String ModInt_RtName_Amm = 'Amministrativo';
    public static final String ModInt_RtName_Ups = 'UPS';

    //26/04/2019:ABorsani: aggiunta per 22013 - ODS gestiti da Primetech
    public  static  final   String  MODINT_TIPO_AMM     =   'Amministrativo';
    public  static  final   String  MODINT_TIPO_UPS     =   'UPS';
    public  static  final   String  MODINT_TIPO_UpsPrim =   'UPS Primetech';
    //

    public static final String ModInt_InGaranzia = 'Garanzia';
    public static final String ModInt_NonGaranzia= 'Fuori garanzia';
    public static final String ModInt_OrigServiz_Buoni    = 'BT-3545 Blocchetto Buoni Assistenza Tecnica';
    //13/05/2016:ABorsani:aggiunto criterio per i buoni
    public static final String ModInt_OrigBuoni_Cant      = 'Buono Supporto Cantiere';
    //
    public static final String ModInt_TipoServ_Interv = 'Intervento Standard';
    public static final String ModInt_TipoServ_MessaServ = 'Messa in Servizio Standard';
    //02/04/2012:ABorsani: creata costante per creazione evento CAT da tkt
    public static final String ModInt_TipoServ_SupportTel = 'Supporto Telefonico in sede';

    public static final String ArtSost_Stato_DaSpedireNoReintegro = 'Da spedire senza reintegro';
    public static final String ArtSost_Stato_DaSpedire = 'Da spedire';
    public static final String ArtSost_Stato_DaTenere = 'Da Tenere';

    //28/04/2015:ABorsani: aggiunta variabile
    public static final String ArtSost_Difetto_Guasto = 'Guasto';

    //26/06/2012:ABorsani: aggiunta costante per causale
    public static final String DDT_Caus_ResoSA='Reso da Sostituzione Anticipata';

    //29/07/2011:ABorsani: aggiunta costante per trigger DDT e pagine VF
    public static final String DDT_STAGE_CHIUSO       = 'Chiuso';
    public static final String DDT_STAGE_APPROVATO    = 'Approvato';

    public static final String DDT_TIPO_UPS           = 'UPS';

    //29/07/2015:SAnastasi: PPM Luglio 2015 - ticket 82369: add
    public static final String DDT_STAGE_APERTO       = 'Aperto';
    //

    //26/09/2011:ABorsani: messaggio errore trigger Intervento_BI_BU_AccountCAT,
    //                                                  DDT_BI_BU_AccountCAT,
    //                                                  Ordine_BI_BU_AccountCAT
    public static final String missingTitolareCAT = 'Non esiste alcun utente definito come titolare del CAT per l\'utenza attuale: '+
                        'contattare l\'amministratore di sistema';
    public static final String DESTINAZIONE_REGGIO_EMILIA = 'REGGIO EMILIA';

    public static final String RUOLO_CLIENTE_IQ_GARA = 'IQ in gara';
    public static final String RUOLO_CLIENTE_IQ_AGGIUDICATARIO = 'IQ Aggiudicatario';

    //28.03.2012-AlbertoF: create costanti per calcolo Region di Competenza in Progetto
    public static final String RUOLO_CLIENTE_SUBAPPALTO_IQ_AGG = 'Subappalto IQ Aggiudicatario';
    public static final String RUOLO_CLIENTE_IMPRESA_EDILE_AGG = 'Impresa edile aggiudicataria';
    public static final String RUOLO_CLIENTE_Installatore = 'Installatore';
    public static final String RUOLO_CLIENTE_Costruttore = 'Costruttore';

    //01/07/2010:ABorsani: create costanti per associazione progetto trattativa
    public static final String RUOLO_CLIENTE_PROGETTO_ESECUTIVO = 'Studio progettazione esecutiva';
    public static final String RUOLO_CLIENTE_PROGETTO_ESECUTIVO_MASSIMA = 'Studio progettazione di massima';
    public static final String RUOLO_CLIENTE_IMMOBILIARE = 'Immobiliare';

    public static final String PROFILE_FTC_MKT = '00e200000014qYD'; // Aggiunta  il 22/03/2016 Roberto
    public static final String PROFILE_FTC_IMM = '00e200000014qYB'; // Aggiornata il 22/03/2016 Roberto
    public static final String PROFILE_FTC_ST = '00e200000014qYG'; // Aggiornata il 22/03/2016 Roberto
    public static final String PROFILE_FTC_MKT_GG = '00e200000014qYE'; // Aggiornata il 22/03/2016 Roberto
    public static final String PROFILE_KAP = '00e200000014qYC'; // Aggiornata il 22/03/2016 Roberto
    public static final String PROFILE_FTC_KAP = '00eR0000000MCwr';
    public static final String PROFILE_ADMIN = '00e20000000qS84'; // uguale in ogni ambiente
    public static final String PROFILE_RM = '00e200000014qYJAAY';
    public static final String PROFILE_ZDCS = '00e2000000153Ge'; // Aggiunto da Roberto il 18/02/2015

    // Budget di Vendita (Previsioni di Chiusura) - ID Salesforce File Excel in Documenti
    public static final String BDGT_VDT_RE = '01520000000j9uT';
    public static final String BDGT_VDT_DCI = '01520000000j9uS';

    //05/10/2011:ABorsani: create per impedire chiusura del modulo utenti NON CAT
    public static final String PROFILE_STC_BO_CAT = '00eL0000000LrEP';

    // Progetto - Stato
    public static final String PROGETTO_STATO_CHIUSO = 'CHIUSA';
    public static final String PROGETTO_STATO_CHIUSURA_FORZATA = 'CHIUSURA FORZATA';
    public static final String PROGETTO_STATO_IN_GARA = 'IN GARA';
    public static final String PROGETTO_STATO_AGGIUDICATA = 'AGGIUDICATA';
    //01/07/2010:ABorsani e AFranzini: aggiunta costante per associazione progetto-trattativa
    public static final String PROGETTO_STATO_ESECUZIONE = 'ESECUZIONE';
    //22.12.2011:AFranzini
    public static final String PROGETTO_STATO_IN_PROGETTAZIONE = 'IN PROGETTAZIONE';
    public static final String PROGETTO_STATO_SOSPESA = 'SOSPESA';
    public static final String PROGETTO_STATO_BANDO = 'BANDO';

    // Progetto - Clienti Coinvolto - Ruolo
    public static final String CLIENTE_COINVOLTO_NON_DEFINITO = 'Non definito';

    // Progetto - Team Azione - Ruolo
    public static final String TEAM_AZIONE_PLAYER = 'Player';
    public static final String TEAM_AZIONE_TEAM   = 'Team';
    public static final String TEAM_AZIONE_PER_CONOSCENZA = 'Per Conoscenza';

    // User Spec Reference Bandi
    // @todo: rinominare nome con User davanti
    public static final String SPEC_REFERENTE_BANDI = 'Referente bandi';

    // Eventi - Tipo
    public static final String EVENT_VISITA = 'Visita';
    public static final String EVENT_ATTIVITA = 'Attività';

    //04/03/2011:ABorsani: create costanti per durata visita/attività
    public static final String evtMorning = 'Mattina';
    public static final String evtAfternoon = 'Pomeriggio';
    public static final String evtEvening = 'Sera';
    public static final String evtAllDay = 'Intera giornata';
    public static final String evtInsertManual = 'Inserimento manuale';

    // Eventi - Causali Visita
    // NON COMPRENDE LE CAUSALI CONDIVISE CON GLI ALTRI TIPO EVENTO
    /*public static final Set<String> CAUSALI_VIS =
    new Set<String>{ 'Affiancamento',
                    'Ordine',
                    'Trattativa/Preventivo/Offerta',
                    'Info Prodotto/Documetazione',
                    'Visita Cantiere',
                    'Assistenza Post Vendita',
                    'Accordo Commerciale',
                    'Resi',
                    'Presentazione SW Tecnici',
                    'Disservizio',
                    'Recupero Crediti',
                    'Punto Vendita',
                    'Promozione',
                    'VDI',
                    'ChiusuraTO',
                    'Riunione Clienti',
                    'Valigia LL_LT',
                    'Valigia Axolute Campionario',
                    'Valigia Axolute Completa',
                    'Zucchini',
                    'Legrand',
                    'Cofanetto Cataloghi',
                    'Valigia Vela Nuove Estetiche',
                    'Valigia Matix 08',
                    'Cablofil',
                    'Assortimento mix/nuovi prodotti',
                    'Magazzini/Rilevamento sell out',
                    'MyHome'
                    };

    // Eventi - Causali Attività
    // NON COMPRENDE LE CAUSALI CONDIVISE CON GLI ALTRI TIPO EVENTO
    public static final Set<String> CAUSALI_ATT =
    new Set<String>{ 'Coordinamento-Assistenza',
                    'Corso-Formazione-Videoconferenza',
                    'Ferie-Permessi-Festività',
                    'Fiera',
                    'Malattia',
                    'Preventivazione/Offerte',
                    'Recupero Fiera-Altro',
                    'Riunione (Region, Sede, ecc)',
                    'Tutor',
                    'Ufficio/Poc',
                    'Altro'
                    };*/

    // Nota Spese - Voce Spesa - Causali
    // Causale Ticket non è compresa nel totale Nota Spese
    public static final String  VOCE_SPESA_CAUSALE_TICKET = '16 - N° ticket restaurant';
    public static final integer CodVoceSp_CausTicket = 16;

    // Causali Auto -
    public static final String  VOCE_SPESA_CAUSALE_AUTO_AZIENDALE = '1 - Km auto aziendale';
    public static final String  VOCE_SPESA_CAUSALE_AUTO_PROPRIA = '2 - Km auto propria';
    public static final String  TIPO_AUTO_AZIENDALE = 'Auto Aziendale';
    public static final String  TIPO_AUTO_PROPRIA = 'Auto Propria';
    //21/05/2013:ABorsani: creata costante
    public static final String  TIPO_AUTO_SCHEDA_CARB = 'Scheda Carburante';

    //02/12/2014 Roberto per Gestione Rimborso Fisso
    public static final String  VOCE_SPESA_RIMBORSO_FISSO = '17 - Quota Fissa di Rimborso';
    public static final integer CodVoceSp_RimbFisso = 17;
    // Potenzialità - Tipo
    public static final String POTENZIALIT_GGRIV = 'GG - RIV';
    public static final String POTENZIALIT_IQ = 'IQ';
    public static final String POTENZIALIT_ST = 'ST';

    // Ruoli - usati in Parco Clienti e invio notifica segretaria
    public static final String RUOLO_DIY = 'DIY';
    public static final String RUOLO_RM = 'RM';
    public static final String RUOLO_RV = 'RV';
    public static final String RUOLO_RVM = 'RVM';
    public static final String RUOLO_SEG = 'SEG';
    //06/2018:Escudo aggiunta per CRM-1073: nuova org vendita
    public static final String RUOLO_SEG_PR = 'SEG-PR';
    //
    public static final String RUOLO_FTC = 'FTC';
    public static final String RUOLO_AGT = 'AGT';
    public static final String RUOLO_AGE = 'AGE';
    public static final String RUOLO_COO = 'COO';
    public static final String RUOLO_KAP = 'KAP';
    public static final String RUOLO_KAM = 'KAM';
    public static final String RUOLO_KAU = 'KAU';
    // Roberto 25/7/2018
    public static final String RUOLO_KAM_PR = 'KAM-PR';
    public static final String RUOLO_KAU_PR = 'KAU-PR';
    // Roberto 15/6/2018
    public static final String RUOLO_CIT = 'CIT';

    // AFranzini: 08.08.2012
    public static final String RUOLO_DSI = 'DSI';
    public static final String RUOLO_DCI = 'DCI';
    public static final String RUOLO_DCIMSE = 'DCI-MSE';

    //11/01/2018:ABorsani: aggiunto per blocco erogazione One-Shot NC
    public static final String RUOLO_MKO  = 'MKO';
    //

    //Ramona
    public static final String RUOLO_STC = 'STC';

    //Ramona 07/02/2014
    public static final String RUOLO_MSE = 'DCI-MSE';

    // Roberto 11/10/2010
    public static final String RUOLO_GDPE= 'GDPE';

    // Region DIY - usato in Parco Clienti
    public static final String REGION_DIY = 'DIY';

    // Prefisso region clienti Italia
    public static final String PREFIX_REGION_IT='Region';

    //Account - Aree di competenza - usate per invio notifica segretaria
    public static final String CANALE_TERRITORI_STC   = 'STC - Call Center'; //DEFINITA SOLO PER COMPLETEZZA DI INFORMAZIONE
    public static final String CANALE_TERRITORI_KAP   = 'KAP - Key Account & Project';
    public static final String CANALE_TERRITORI_DIY   = 'DIY - Grande Distribuzione';
    public static final String CANALE_TERRITORI_DCI   = 'DCI - Direzione Commerciale Italia';
    public static final String CANALE_TERRITORI_GDPE  = 'MKE - Marketing Estero';
    //16/12/2013:Aborsani: aggiunte aree di competenza
    public static final String CANALE_TERRITORI_WEB   = 'WEB - Portale Web';
    public static final String CANALE_TERRITORI_WUE   = 'WUE - Web User Estero';

    //AFranzini-18/07/2011: Account - Posta Elettronica
    public static final String EMAIL_DEFAULT='NO@EMAIL.IT';

    //18/07/2011:ABorsani: creata per inserimento cliente portale CAT
    public static final String CANALE_TERRITORI_STC_CAT= 'STC - CAT';

    //Ramona - 16 aprile 2010
    // Valore campo "Tipo Oportunità" Oggetto progetti
    public static final String TIPO_PROGETTO_LAVORO='LAVORO';
    public static final String TIPO_PROGETTO_GRANDE_LAVORO='GRANDE LAVORO';
    public static final String TIPO_PROGETTO_SEGNALAZIONE='SEGNALAZIONE';

    //02/03/2011:ABorsani: costanti per punteggi controllo duplicati
    public static final integer duplThreshold = 14;
    public static final integer matchScore_Table = 0;
    public static final integer matchScore_Name_Addr_Phone = 29;
    public static final integer matchScore_Name_Addr = 14;
    public static final integer matchScore_Name_Phone = 16;
    public static final integer matchScore_Name = 2;
    public static final integer matchScore_Addr_Phone = 18;
    public static final integer matchScore_Addr = 4;
    public static final integer matchScore_Phone = 6;
    public static final integer matchScore_None = 0;

    //29/09/2010:ABorsani:variabile per variazione anagrafica cliente fatturabile
    public static final String anagWEA = 'Anagrafica WEA';

    //12.11.2010:AFranzini:variabile per disattivazione/riattivazione cliente e nominativi
    public static final String anagClienteNonAttivo = 'Cliente Non Attivo';
    public static final String anagClienteAttivo = 'Anagrafica Base';
    public static final String anagNominativoNonAttivo = 'Nominativo Non Attivo';
    public static final String anagNominativoAttivo = 'Nominativo Base';

    //16.12.2010: AFranzini:costanti per disattivazione cliente
    public static final String cliAttivo = 'Attivo';
    public static final String cliNonAttivo = 'Non Attivo';

    //08.08.2012: AFranzini:tipo record Variazione WEA per Account
    public static final String RECORD_TYPE_WEA = '01220000000PuUXAA0';

    //Ramona - Causali usate Documentazione Tecnica
    public static final String CauMovCarico = 'Carico';
    public static final String CauMovScarico = 'Scarico';
    public static final String CauMovImpegnato = 'Impegnato';

    //06/07/2011: Ramona - Valori preventivo per creazione task
    public static final Integer ValPrevMH = 2000;
    public static final Integer ValPrevVideo = 2000;
    public static final Integer ValPrevTVCC= 2000;
    public static final Integer ValPrevQuadri= 2000;

    public static final String ServPrevQuadri= 'Preventivi Quadri';
    public static final String ServPrevMH= 'Preventivi My Home';
    public static final String ServPrevVideo= 'Preventivi Video';
    public static final String OggPrevTVCC= 'TVCC';

    //13/09/2011:ABorsani:creata costante per trigger Caso_BU_CampagnaPromo
    //16/01/2013:ABorsani: modificato valore da Promozione a Telemarketing
    //12/04/2016:LCoccia: modificato valore da Telemarketing a Top GG
    public static final String CampType_PROMO = 'Top GG';

    // 04/04/2012:RDellAcqua: Costante creata per trigger CASO: CASO_AI_AU_NotificaPrevFTCRetail
    public static final String CampName_TOPGG = 'TOP GG';

    // 07/12/2011 Roberto creata costante per classe ImportaTrattativa utilizzata in progetti
    public static final String ConcorrenteBT= 'BT - Bticino';

    //04/01/2012:ABorsani: costante per oggetto Z_Caso_Costi__c
    public static final String InsQty_1 = '1';

    //12/01/2012: costanti prefatturazione CC
    public static final String TktSubject_AttivSitoProf = 'Attivazione Sito Professionisti';
    public static final String TktSubject_RegistrSitoProf = 'Registrazione Sito Professionisti';

    public static final String user_WebServ       = 'webserv';
    public static final String TktOrigin_STC      = 'STC FTC-CAT';
    //20/06/2017:ABorsani:aggiunto per fatturazione tkt
    public static final String TktOrigin_AppEliot = 'App Eliot';

    public static final String CasoCosto_TktTariffa4 = 'Ticket Tariffa 4';
    
    //02/02/2022: replaced for BICSWT-1277 Errore calcolo Fatturazione ticket mese di gennaio
    //public static final String CasoCosto_TktTariffa18 = 'Ticket Tariffa 18';
    public static final String CasoCosto_TktTariffaQuadro = 'Ticket Tariffa 19,5';
    //

    public static final String CasoCosto_TktTariffa   = 'Ticket Tariffa';
    public static final String TktTariffa_Internet    = 'Internet - ';
    public static final String TktTariffa_Telefonico  = 'Telefonico - ';
    public static final String TktOrigin_Internet     = 'Internet';
    public static final String TktSubject_PrevQuadro  = 'Preventivo Quadro';

    //18/03/2014:ABorsani: creata per generazione rich prev da tkt
    public static final String tktServ_PrevQuadri = 'Preventivi Quadri';

    //02/04/2012:ABorsani: create per generazione evento CAT da tkt
    public static final String tktOgg_SupportoApp     = 'Supporto su appuntamento';
    public static final String tktOgg_RichiestaInt    = 'Richiesta Intervento';

    public static final String FattCC_STAGE_APERTO = 'Aperto';
    public static final String FattCC_STAGE_CHIUSO = 'Chiuso';
    public static final String InsertManuale = 'Manuale';

    public static final String RT_CasoCosti_TarifTkt_DevName = 'TariffaTicket_RT';
    public static final String RT_CasoCosti_VocSpes_DevName = 'VoceSpesa_RT';

    //23/03/2012:ABorsani: stato Completo
    public static final String Caso_Status_Completo = 'Completo';
    public static final String Caso_Status_Chiuso = 'Chiuso';
    //10/07/2012:ABorsani: stato "Da Assegnare"
    public static final String Caso_Status_Assegn = 'Da Assegnare';
    //18/03/2014:ABorsani: creata "In Carico"
    public static final String Caso_Status_InCarico = 'In carico';

    public static final String Caso_Origin_800 = '800.837.035';
    public static final String Caso_Servizio_AnagCli = 'Anagrafica Clienti';
    //09/01/2016 Escudo: aggiunte varie per ticket
    public static final String Caso_Servizio_AnagCont = 'Anagrafica Contatti';
    public static final String Caso_Origin_ServAut = 'Servizi automatici';
    public static final String Caso_Oggetto_NewUpdAnag = 'Nuova/Variazione Anagrafica';

    public static final String Profile_Name_Amm = 'Amministratore del sistema';
    public static final String Profile_Name_STCADM = 'Z_STC_ADM';
    public static final String Profile_Name_WSADM = 'Z_WS_ADMIN';
    // Roberto 14/7/2017: costante per permettere cancellazione MembriCampagna in
    // attività di merge contatto al callCenter
    public static final String Profile_Name_STCFO = 'Z_STC_FO';
    //Ramona 22/09/2017: inserita per permettere la cancellazione MembriCampagna al gruppo CRM
    public static final String Profile_Name_CRM = 'Z_CRM';

    //07/02/2012:ABorsani: costante per definire lo stato dell'impianto
    public static final String Asset_Stato_Attivo = '1';

    // 04/04/2012:RDellAcqua: Costante creata per trigger CASO: CASO_AI_AU_NotificaPrevFTCRetail
    public static final String FTC_RETAIL_ROLE = 'Retail';

    //30/10/2012:ABorsani: messaggio per errore web service sconti
    public static final String msgErrorWsSconti = 'Non è possibile recuperare gli sconti: contattare l\'amministratore di sistema';

    //07/01/2013:ABorsani: costanti stato richiesta preventivo e offerta
    public static final String RP_STAGE_BOZZA             = 'Bozza';
    public static final String RP_STAGE_APERTA            = 'Aperta';
    public static final String RP_STAGE_InOfferta         = 'In Offerta';
    public static final String RP_STAGE_InApprovazione    = 'In Approvazione';
    public static final String RP_STAGE_APPROVATA         = 'Approvata';
    public static final String RP_STAGE_NonApprovata      = 'Non Approvata';
    public static final String RP_STAGE_ANNULLATA         = 'Annullata';
    public static final String RP_STAGE_PRESENTATA        = 'Presentata';
    public static final String RP_STAGE_ACCETTATA         = 'Accettata';
    public static final String RP_STAGE_RIFIUTATA         = 'Rifiutata';
    public static final String RP_STAGE_RICH_REVISIONE    = 'Richiesta Revisione';
    public static final String RP_STAGE_ACCETTATA_NOTRATT = 'Accettata senza trattativa';
    public static final String RP_STAGE_ACCETTATA_TRATT   = 'Accettata con trattative';
    public static final String RP_STAGE_PERSA             = 'Persa';
    //21/03/2014:ABorsani: aggiunta costante
    public static final String RP_STAGE_CHIUSA            = 'Chiusa';
    //16/09/2014:ABorsani: aggiunta costante
    public static final String RP_STAGE_ORDACQ            = 'Ordine Acquisito';

    public static final String OFFERTA_STAGE_DaAssegnare      = 'Da Assegnare';
    public static final String OFFERTA_STAGE_ELABORATA        = 'Elaborata';
    public static final String OFFERTA_STAGE_InOfferta        = 'In Offerta';
    public static final String OFFERTA_STAGE_InApprovazione   = 'In Approvazione';
    public static final String OFFERTA_STAGE_NonApprovata     = 'Non Approvata';
    public static final String OFFERTA_STAGE_NonRealizzabile  = 'Non Realizzabile';
    public static final String OFFERTA_STAGE_ANNULATA         = 'Annullata';
    public static final String OFFERTA_STAGE_ACCETTATA        = 'Accettata';
    public static final String OFFERTA_STAGE_PERSA            = 'Persa';
    public static final String OFFERTA_STAGE_CHIUSA_REVISIONE = 'Chiusa Per Revisione';
    public static final String OFFERTA_STAGE_NonPresentata    = 'Non Presentata';
    public static final String OFFERTA_STAGE_InLavorazione    = 'In Lavorazione';
    public static final String OFFERTA_STAGE_RICH_REVISIONE   = 'Richiesta revisione';
    //20/05/2015:SAnastasi: aggiunte costanti
    public static final String OFFERTA_STAGE_ORDACQ            = 'Ordine acquisito';
    public static final String OFFERTA_STAGE_ORDACQ_RICH_VAR   = 'Ordine acquisito Rich. Variante';
    //

    //01/09/2015:ABorsani:gestione varianti
    public static final String OFFERTA_STAGE_REVISIONE_VAR    = 'Chiuso Richiesta Revisione';
    public static final String OFFERTA_STAGE_ACCRICHVAR       = 'Accettato - Richiesta Variante';

    //15/01/2013:ABorsani: costanti pagina creazione offerte
    public static final String RP_FUNZIONE_RICHIEDENTE        = '[RICHIEDENTE]';
    public static final String RP_FUNZIONE_PREVENTIVISTA      = '[PREVENTIVISTA]';
    public static final String RP_SISTEMA_TIPRE               = 'Elaborazione Tipre';
    public static final String RP_SISTEMA_TERZIARI            = 'Sistemi terziari';
    public static final String RP_SISTEMA_MYHOME              = 'My Home';
    public static final String RP_SISTEMA_QUADRI              = 'Quadri';
    public static final String RP_SISTEMA_QUADRI_OLD          = 'Quadri OLD';
    public static final String RP_SISTEMA_EDM_ITALIA          = 'EDM Italia';
    public static final String RP_SISTEMA_EDM_ESTERO          = 'EDM Estero';
    public static final String RP_SISTEMA_ZUCCHINI_ITALIA     = 'Zucchini Italia';
    public static final String RP_SISTEMA_ZUCCHINI_ESTERO     = 'Zucchini Estero';
    public static final String RP_SISTEMA_MEDIA_TENSIONE      = 'Media Tensione';
    public static final String RP_SISTEMA_CEB                 = 'Ceb quadri speciali';
    public static final String RP_SISTEMA_RTA                 = 'RTA';
    public static final String RP_SISTEMA_GAMMAP              = 'GammaP speciale';
    public static final String RP_SISTEMA_CABLOFIL            = 'Cablofil speciale';
    public static final String RP_SISTEMA_BMS                 = 'BMS';
    public static final String RP_SISTEMA_TERZ_OSP            = 'Terziario Ospedaliero';
    // 14/10/2015 -RB: aggiunto Catalogo Estero
    public static final String RP_SISTEMA_CATALOGO_ESTERO     = 'Catalogo Estero';
    // end

    public static final String OFFERTA_GASMED_TESTALETTO      = 'Integrato in Testaletto';

    public static final String CodiceCertPrefix               = 'BT2B';

    public static final String OFFERTA_SISTEMA_TESTALETTO     = 'Testaletto';
    public static final String OFFERTA_SOFTWARE_TIQUADRI      = 'Tiquadri';
    public static final String OFFERTA_SOFTWARE_YOUPROJECT    = 'YouProject';
    public static final String OFFERTA_SOFTWARE_TESTALETTO    = 'Testaletto Config';

    //13/05/2014:ABorsani: create costanti per generazione ticket da preventivo
    public static final String mercato_Industriale            = 'INDUSTRIALE';
    public static final String mercato_Residenziale           = 'RESIDENZIALE';
    public static final String settore_Infrasttr              = 'INFRASTRUTTURE';
    public static final String settore_Abitazione             = 'ABITAZIONI';

    // 21.03.2013:AFranzini: Corsi di Formazione
    public static final String TIPO_CAMPAGNE = 'Corso di Formazione';
    public static final String TIPO_CAMPAGNE_TP = 'Tour Promozionale'; // Roberto:13/04/2015
    public static final String STATO_CAMPAGNA_PIANIFICATO = 'Pianificato';
    public static final String STATO_CAMPAGNA_CHIUSO = 'Chiuso';
    public static final String STATO_CAMPAGNA_COMPLETO = 'Completo';
    public static final String STATO_INVITATO = 'Invitato';
    public static final String STATO_ISCRIZIONE = 'Iscrizione';
    public static final String STATO_PARTECIPAZIONE = 'Partecipazione';
    public static final String STATO_PRANZO = 'Pranzo';

    //16/05/2013:ABorsani:aggiunte costanti per "Richiesta Quadro"
    public static final String OFFERTA_RICHIESTAQUADRI_DAINVIARE = 'Da Inviare';
    public static final String OFFERTA_RICHIESTAQUADRI_INAPPROVAZ= 'In Approvazione';
    public static final String OFFERTA_RICHIESTAQUADRI_APPROVATA = 'Approvata';
    public static final String OFFERTA_RICHIESTAQUADRI_RIFIUTATA = 'Rifiutata';
    public static final String OFFERTA_RICHIESTAQUADRI_RICH_CORSO = 'Richiesta in corso';

    //17/09/2013:ABorsani: create variabili
    public static final String OFFERTA_FEEDBACK_ACQ_QMC       = 'Acquisito QMC';
    public static final String OFFERTA_FEEDBACK_ACQ_MATERIALE = 'Acquisito Materiale Sciolto';
    public static final String OFFERTA_FEEDBACK_PERSA         = 'Persa';

    //05/07/2013; RTocchella: Segnalazioni
    //24/05/2016: RTocchella: commentati in quanto sostituiti dalla classe util_Segnalazioni
    // Id dei tipi record MicroSegnalazione
    //public static final String RECORD_TYPE_MM = 'Microsegnalazione';
    //public static final String RECORD_TYPE_MM_STC = 'MM_BO';
    //public static final String RECORD_TYPE_MM_ASS_STC = 'Microsegnalazione_Assegna_STC';


    public static final String SM_STATO_BOZZA = 'Bozza';
    public static final String SM_STATO_GESTIONE = 'In Gestione';
    public static final String SM_STATO_PUBBLICATO = 'Pubblicato';
    public static final String SM_STATO_GESTIONE_STC = 'In Gestione STC';
    public static final String SM_STATO_CHIUSO = 'Chiuso';
    public static final String SM_STATO_ASSEGN_STC = 'Assegnata STC';
    public static final String SM_STATO_RISOLTO = 'Risolto';

    //05/11/2013:ABorsani: create variabili
    public static final String ASSET_TIPO_IMPIANTO_MH = 'MH - MyHome';
    public static final String FUNZIONALITA_MH        = 'MH';

    //04/02/2014:AFranzini: variabili per Documentazione WEA
    public static final String DOCWEA_CARTA_INTESTATA = 'Pdf Carta Intestata';
    public static final String DOCWEA_ALIAS_UTECLE = 'BTCLE';
    public static final String DOCWEA_ALIAS_UTECLEX = 'btclex';
    public static final String DOCWEA_ALIAS_UTEGDP = 'GDP';
    public static final String DOCWEA_ALIAS_UTEGDPE = 'GDPE';
    public static final String DOCWEA_ALIAS_UTESABRI = 'brina';
    public static final String DCI_MSE_PROFILE_NAME = 'Z_DCI_MSE';
    public static final String STC_BO_WEA_PROFILE_NAME = 'Z_STC_BO_WEA';

    //11/02/2014:ABorsani: creata costante
    public static final String ASDF_Addr_NotValidated='Not Validated';

    //24/03/2014:Afranzini: variabili per Impianti-Contratti-Ods
    public static final String CLINONACRM = '7777-001';
    public static final String ODS_PROVENIENZA_TKT = 'Ticket';
    public static final String ODS_PROVENIENZA_PREV = 'Preventivo';
    public static final String ODS_PROVENIENZA_CLIFTC = 'Cliente/FTC';
    public static final String ODS_PROVENIENZA_eCOMM  = 'E - Commerce';

    //18/12/2014:ABorsani:sostituito valore
    //public static final String ODS_CONDPAGAM_BONIFICO = 'Bonifico anticipato / MAV';
    public static final String ODS_CONDPAGAM_BONIFICO = 'Bonifico anticipato';
    public static final String ODS_CONDPAGAM_INESSERE = 'Condizioni in essere';
    public static final String CONTRACT_PROVENIENZA_BO = 'Back Office';
    public static final String CONTRACT_PROVENIENZA_ECOMM = 'E - Commerce';

    //09.06.2014:AFranzini
    public static final String ODS_BOZZA = 'Bozza';
    public static final String ODS_PREVENTIVATO = 'Preventivato';
    public static final String ODS_REGISTRATO = 'Registrato';
    public static final String ODS_INLAVORAZIONE = 'In Lavorazione';
    public static final String ODS_CHIUSO = 'Chiuso';
    public static final String ODS_ANNULLATO = 'Annullato';
    //17/01/2016:EScudo
    public static final String ODS_RECALL = 'Recall';

    public static final String ASSET_ORIGINE_eCOMM = 'e-commerce';

    //09.07.2014:AFranzini
    public static final String ODS_TIPOSERV_MH_INTCAT         = 'MH - Intervento CAT';
    public static final String ODS_TIPOSERV_MH_EstGAR         = 'MH - Estensione Garanzia';
    public static final String ODS_TIPOSERV_UM_EXC            = 'UM - Exchange';
    public static final String ODS_TIPOSERV_UM_ASSTECN        = 'UM - Contratti Assistenza Tecnica';
    public static final String ODS_TIPOSERV_UM_ASSONSITEFG    = 'UM - Assistenza on Site F.G.';
    public static final String ODS_TIPOSERV_UM_INTVERTECN     = 'UM - Intervento per Verifica Tecnica';
    public static final String ODS_TIPOSERV_UM_MESINFUNZ      = 'UM - Messa in Funzione';
    public static final String ODS_TIPOSERV_UM_PERMUTA        = 'UM - Permuta';
    public static final String ODS_TIPOSERV_UM_RIPARAZ        = 'UM - Riparazione';
    public static final String ODS_TIPOSERV_UM_SOSTFG         = 'UM - Sostituzione F.G.';
    public static final String ODS_TIPOSERV_UM_VISMANPREV     = 'UM - Visita di Manutenzione Preventiva';
    public static final String ODS_TIPOSERV_UM_ASSONSITEGAR   = 'UM - Assistenza On Site in Garanzia';
    public static final String ODS_TIPOSERV_UM_MANDACONTR     = 'UM - Manutenzione da contratto';
    public static final String ODS_TIPOSERV_ST_TERZ           = 'ST - Terziario';

    //28/01/2019:ABorsani: aggiunte per "22013 - ODS gestiti da Primetec"
    public  static  final  String ODS_TIPOSERV_PTASSTEC    = 'PT - Assistenza Tecnica';
    public  static  final  String ODS_TIPOSERV_PTMESSFUNZ    = 'PT - Messa in funzione';
    //

    //06/17/2015:SAnastasi:OdS per Contratti UM
    public static final String ODS_TIPOSERV_UM_CONTRATTI = 'UM - Contratti';

    //06/11/2014:ABorsani: aggiunta variabile per stato contratto
    public static final String CONTRACT_STATUS_ATTIVATO   = 'Attivato';
    public static final String CONTRACT_STATUS_SCADUTO    = 'Scaduto';
    public static final String CONTRACT_STATUS_CESSATO    = 'Cessato';
    public static final String CONTRACT_STATUS_BOZZA      = 'Bozza';

    //20/05/2015:ABorsani: aggiunta per gestione KEORT
    public static final String ODS_KEORT_ART1 = 'LG-V/INSTMODP';
    public static final String ODS_KEORT_ART2 = 'LG-V/INSTCONVP';

    // 28.11.2014:Roberto per gestione ws tipre listino CT nome elenco valori per fornitori
    public static final String FOR_PRD_NO_BT = 'FOR_PRD_NO_BT';
    public static final String PREFIX_LST_CT = 'CT';

    // 17/03/2015:Roberto Stato Accordo Studio
    public static final String AS_STATO_APPROVATO = 'Approvato';
    public static final String AS_STATO_REVOCATO = 'Revocato';

    // 08/05/2015:Roberto Valore di default Elenco di Selezione Codice Esic in Gestione Sconti GG
    public static final String SCGG_CODESIC = 'Seleziona un codice';

    //11/02/2016:ABorsani:variabili per metodi di test motivo spesa
    public static final String motivoSpesa_08 = '08';

    //11/11/2016: Escudo: stringa per WS_Iam_Creazione Anagrafica
    public static final String cognome_TITOLARE = 'TITOLARE';

    //16/11/2016: Escudo: stringa per CampaignMember_BU_AggiornaStato
    public static final String Stato_MembroCampagna_Acquistato = 'Acquistato';
    public static final String Stato_MembroCampagna_Abilitato = 'Abilitato';

    //16/11/2016: Escudo: stringhe per MergeContacts
    public static final String Stato_nominativo_Cancellazione = 'Cancellazione in corso';
    public static final String Stato_nominativo_Attivo = 'Attivo';
    public static final String Seleziona_Principale = 'Seleziona Principale';
    public static final String Inoltro_BO = 'Inoltro BO';
    public static final String Non_Doppio = 'Non Doppio';
    public static final String Deduplica = 'Deduplica';
    public static final String DeduplicaContatto = 'Deduplica Contatto';

    //20/01/2017: Escudo: stringhe per Ods combo
    public static final String Inclusi = 'INCLUSI';
    public static final String Esclusi = 'ESCLUSI';

    public static final String API_NAME_FIELDSET_PRICE_QUADRI     = 'ManagePrice_Quadri_v2';
    public static final String API_NAME_FIELDSET_PRICE_QUADRI_OLD = 'ManagePrice_Quadri';

    //08/01/17 EScudo: stringhe per sito attivazione
    public static final String tipoContratto31 = '31';
    public static final String tipoServizio11 = '11';
    public static final String tipoServizio21 = '21';
    public static final String tipoServizio31 = '31';
    public static final String tipoServizio41 = '41';
    //MMARINELLI 20240123 BICSWT-1699 - Aggiunta tipi servzio
    public static final String tipoServizio12 = '12';
    public static final String tipoServizio13 = '13';
    public static final String tipoServizio14 = '14';
    public static final String tipoServizio33 = '33';
    public static final String tipoServizio34 = '34';
    public static final String tipoServizio35 = '35';
    public static final String tipoServizio42 = '42';
    public static final String tipoServizio51 = '51';
    public static final String tipoServizio61 = '61';




    public static final String images = 'images/';
    public static final String CONTRACT_ALERT_DAYS   = '90 giorni';
    public static final String WS_MissingAssetSerial   = 'Numero seriale non trovato';//in italiano

    // 02/04/2019 MRigamonti CSS Trattativa
    public static final String coloreTrattativaChiaro = '#f9827f';
    public static final String coloreTrattativaScuro = '#fc4f59';
    public static final String coloreiconaTrattativa = '#f36e83';
    public static final String iconaTrattativa = '/apexpages/slds/latest/assets/icons/custom/custom53.svg';

    //25/11/2019:ABorsani: spostate costanti
    public static final String recType_ImpCritico   = 'Z_ImpCri';
    public static final String subjectImpFiglio     = 'Impianto Figlio';
    public static final String recTypeTrattBozza    = 'Bozza';

    public static final String TRATT_MR01           = 'MR01';
    public static final String MOTIVO_SPESA_BasketGG= '31';
    public static final String OPP_RECTYPE_DEVNAME  = 'Opportunity_Record_Type';
    //

    //15/01/2019 Ftrapani: stato richiesta quadri
    public static final String OFFERTAQDR_INAPPROVAZIONE = 'In Approvazione';
    public static final String OFFERTAQDR_APPROVATA = 'Approvata';
    public static final String OFFERTAQDR_DAINVIARE = 'Da Inviare';

    //06/05/2021::SLantini::BICSWT-947 Merge Clienti FO
    public static final String areeAppartenenzaPrimarie = 'PR, RE, GI, IN';
    public static final String ruoliAreaManager = 'RVM, RVV, SEG';
    public static final String ruoliFTC = 'FTC, COO';
    public static final String AreaManager = 'AM';
    public static final String FTC = 'FTC';
    public static final String NA = 'NA';
    
    //02/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
    public static final String KYBP_Esito_OK            = 'Accettata';
    public static final String KYBP_Esito_FAIL          = 'Respinta';
    public static final String TipoClienteDM_GG         = 'GG';
    public static final String TipoClienteDM_OMAGGIO    = 'OMAGGIO';
    //
    
    public static final String ACC_RT_WEADevName = 'Anagrafica_WEA';
    
    public static final String WEA_VariazWEA_NuovaDest = 'Nuova Destinazione DiY';
    
    //23/09/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
    public static String faseWEA_start          = 'WEA Started';
    public static String faseWEA_DafIntroApprov = 'DafIntroApproval';
    public static String faseWEA_DafMinusApprov = 'ApprovedDAF--';
    public static String faseWEA_FinalApprov    = 'FinalApproval';
    public static String faseWEA_FinalReject    = 'FinalReject';
    //
    
    //28/11/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
    public static final String destMerce_operazDeclass = '04-Declassifica Cliente Destinazione eSic';
    public static final String operWEA_NewAccWithDisc  = 'Creazione Anagrafica con sconti';
    //
}