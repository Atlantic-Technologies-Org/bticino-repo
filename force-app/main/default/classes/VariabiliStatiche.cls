public class VariabiliStatiche
{
    public static Boolean runRecScontistica         = false;
    public static Boolean runAfterDelOpty           = false;
    public static Boolean runImportFromPreventivo   = false;
    public static Boolean runCalcoloTotali          = false;
    public static Boolean runCreaCodMaster          = false;
    public static Boolean runSelMO_Articoli         = false;
    public static Boolean runClonazione             = false;
    public static Boolean runFatturatoPeriodico     = false;
    public static Boolean runSelezioneArticoliMO    = false;
    public static Boolean runCopiaGGRif             = false;
    public static Boolean runChiusuraTrattativa     = false;
    public static Boolean runPropAggiornTratt       = false;


    public static Boolean firstRun                  = true;

    //Ramona 16 aprile 2010 - Clonazione progetto
    public static Boolean runClonazioneProgetto     = true;

    //21/05/2010:ABorsani: creazione fatturato per propagazione C&G
    public static Boolean runPropagazioneConsGrup = false;

    //Alberto 01.07.2010 - Progetti Import Risultati da Trattative
    public static Boolean runImportRisFromOpportunity = false;

    //Alberto 03.10.2011 - Progetti Aggiorna Region di Competenza
    public static Boolean runAggiornaRegionDiCompetenzaProgetti = false;

    //Alberto 24.11.2011 - Progetti Blocca Stato In Gara
    public static Boolean runBloccaStatoInGara = false;

    //Alberto 01.12.2011 - Progetti Rifiuta Bando
    public static Boolean runRifiutaBando = false;

    //Alberto 14.12.2011 - Progetti Invio Mail avviso possibilità creazione Trattative
    public static Boolean runInvioMailAvvisoPossibileCreareTrattative = false;

    //Alberto 11.01.2012 - Progetti Suddividi Potenziale; Progetti Controlla Titolare In Chiusura; Progetti Gestione Bando
    public static Boolean runSuddividiPotenziale = false;
    public static Boolean runControllaTitolareInChiusura = false;
    public static Boolean runGestioneBando = false;

    //Alberto 21.02.2012 - Progetti variabile per superamento test
    public static Boolean runDisattivaTrigger = false;

    //09/07/2010:ABorsani: notifica revoca trattativa associata al progetto
    public static Boolean runNotificaRevoca = false;

    //14/07/2010:ABorsani: valorizzazione Sede Invio MO
    public static Boolean runValorizzaSedeMO = false;

    //14/09/2010:ABorsani: aggiornamento destinazione merce
    public static Boolean runUpdateDestMerce = false;

    //22/09/2010:RDellAcqua: aggiornamento Banca
    public static Boolean runUpdateBanca = false;

    //24/09/2010:RDellAcqua: aggiornamento MacroFamiglia
    public static Boolean runUpdateMacroFam = false;

    //29/09/2010:RDellAcqua: attivazione WEA
    public static Boolean runUpdateAccStartWEA = false;

    //06/10/2010:ABorsani: rileva approvazione soglia 1
    public static Boolean runRilevaApprovSoglia1 = false;

    //14/10/2010:ABorsani: maschera "gestione fatturato" premuto bottone "Salva" o "Calcola"
    public static Boolean isFattPotSave = false;


     //Ramona 21 luglio 2010 - Varibili statiche CallCenter
    public static Boolean runAggMagazzino    = false;

     //28/03/2011 - Varibili statiche disattiva Cliente
    public static Boolean runDisattivaCliente    = false;

    //13/05/2011:ABorsani: calcolo totale nota spese
    //public static boolean runAggiornaTotaleNS = false;

    //20/06/2011:ABorsani: indica se sia stato creato il primo contatto
    //                     dalla maschera di creazione del cliente
    public static boolean runPrivacyWizard = false;

    public static boolean runSendMailTratt = false;

    public static boolean runFattPerBicBatch = false;

    //Ramona 21 luglio 2010 - Gestione notifica Prev FTC/COO
    public static Boolean runNotificaPrev = false;

     //29/08/2011:ABorsani: aggiornamento manuale codice servizi
    public static boolean runCodiceServizi = false;

    //22/07/2011:ABorsani: indica se l'utente sia un CAT
    public static boolean isCatUser = false;

    //02/11/2011:ABorsani: indica se la creazione del modulo avviene dal bottone
    public static boolean runCreateModulo = false;

    //03/11/2011:ABorsani: indica se sia in esecuzione il trigger MAcrocat
    public static boolean runMarchioAcc = false;

    //04/11/2011:ABorsani: indica la macrocategoria del cliente selezionata
    //                     dalla pagina di inserimento del cliente
    public static String selMacroCatAcc = null;

    //22/07/2011:ABorsani: indica se la creazione del cliente avviene dalla
    //                  maschera di ricerca
    public static boolean runClienteWizard = false;

    //13/12/2011:ABorsani: creata per ignorare il trigger sul controllo del blocco
    //                     della modalità di recupero (Opportunity_BU_AUD_CheckModalitaRecupero)
    //                      per alcuni i metodi di test
    public static boolean runTestForOpptyCheckModRec = false;

    //14/02/2012:ABorsani: creata per impedire l'esecuzione dei trigger quando
    //                       viene generata la fatturazione dei call center
    public static boolean runFatturazioneCC = false;

    //18/03/2014:A.Franzini: creata per impedire l'esecuzione dei trigger quando
    //                       viene inserito un Serial Number sul TKT
    public static boolean runSerialNumberCC = false;

    //07/02/2012:ABorsani: indica se sia in esecuzione il controllo dei duplicati debba essere disattivato.
    //                     Viene valorizzata a true dai WS di integrazione "Portale Professionisti" e "My Home"
    public static boolean stopAccountDuplicateCheck = false;

    //03/04/2012:ABorsani: blocco creazione evento cat
    public static boolean runTicketCreateEvtCAT = false;

    //06/06/2012:ABorsani: blocco trigger "Opportunity_AU_NotificaChiusuraDaFlusso"
    public static boolean runChiusuraDaFlusso = false;

    //09/07/2012:ABorsani: indica se è in corso l'invio della mail per MHPro
    public static boolean runMailMHPro = false;

    //30/10/2012:ABorsani: blocca la chiamata alla callout del ws degli sconti (righe MDN e Articoli MO)
    public static boolean stopCalloutWsSconti = false;

    //rpepe 071112
    public static boolean stopVerificaAssociazioneAutoProf = false;

    //rpepe 14/12/12
    public static boolean runTestAdmin = false;

    //17/07/2012:ABorsani: indica se è richiesto il ricalcolo dei totali sul preventivo
    public static boolean runCalcTotRichPrev = false;

    public static boolean runNotificaCode = false;

    //17/09/2012:ABorsani: impedisce l'impostazione del listino di default
    public static boolean stopListinoOffDefault = false;

    //11/10/2012:ABorsani: indica se sia in esecuzione la logica del commissioning
    public static boolean runCommissioning = false;

    //16/10/2012:ABorsani: indica se sia in esecuzione il trigger della normalizzazione
    //                       sulla richiesta preventivo
    public static boolean runNormalizRichPrev = false;

    //19/10/2012:ABorsani: indica se sia stato creato un lavoro per la richiesta preventivo
    
    public static boolean runCreaLavoroRichPrev = false;

    //27/09/2012:RPepe: blocca la chiamata al ws degli sconti
    public static boolean uncallWs = false;

    //08/11/2012:ABorsani: creazione trattativa da richiesta preventivo
    public static boolean runCreaOptyDaRichPrev = false;


    //21/11/2012:ABorsani: indica se sia in esecuzione il trigger della replicazione delle region
    //                       sulla richiesta preventivo
    public static boolean runCopiaRegionDaRichPrev = false;

    //21/11/2012:ABorsani: indica se sia in esecuzione il trigger che controlla il titolare
    //                      dell'offerta e della richiesta preventivo
    public static boolean runSharingCreator = false;

    //19/12/2012:ABorsani: indica se sia stata effettuata valorizzazione delle righe MDN
    public static boolean runValorizzaCampiRigheMDN = false;

    //22/02/2013:ABorsani: indica se sia stato eseguito il controllo del flag "Vendita Diretta"
    public static boolean runRPFlagVenditaDiretta = false;

    //19/02/2013:ABorsani: creata variabile per trigger Contatto
    public static boolean runNormalizzaContatto = false;

    //01/03/2013:ABorsani:creata variabile per eseguire i trigger in fase di conversione
    //                    del lead dal blog professionisti
    public static boolean runLeadConversionBlogProf = false;

    //20/03/2013:Aborsani: creata variabile per eseguire i trigger in fase di conversione
    //                    del lead dal batch "Batch_LeadConversion"
    public static boolean runLeadConversionBatch    = false;

    //11/04/2013:Aborsani: blocco trigger campagna privacy in caso di creazione
    //                      nominativo da portali web
    public static boolean runCreazioneNominativoWeb = false;

    //20/05/2013:ABorsani: indica se sia in corso il controllo sull'approvazione della nota spese
    public static boolean runCheckApprovNS = false;

    //05/03/2013:AFranzini: creata variabile per blocco trigger sui Contratti in salvataggio Registrazione Cliente a CRM
    public static boolean runRegistrazioneClienteACrm = false;
    public static boolean runCreazioneClienteContratto = false;

    //04/06/2013:ABorsani: indica se sia in corso il controllo del flag Sconto Merce
    public static boolean runFlagScontoMerce = false;

    //17/01/2014:ABorsani: creata variabile trigger notifica chiusura offerta lavoro
    public static boolean runMailTa = false;

    //13/03/2014:SAnastasi: blocca il trigger Contatto in after update
    public static boolean stopCopyEUDataToAccount = false;

    //17/03/2014:ABorsani: create per determinare il cambio di stato della richiesta quadri
    public static boolean runSalvaRichQuadriCorso = false;
    public static boolean stopSalvaRichQuadriCorso = false;

    //23/05/2014:ABorsani: creata variabile per ws eCommerce
    public static boolean runWsEcomm = false;

    //12/06/2014:ABorsani: aggiunta variabile
	public static boolean runLeadConversion = false;

	//15/07/2014:ABorsani: creata variabile
	public static boolean runErogaExtraTratt = false;

	//30/06/2015:RDellAcqua: creata variabile
	public static boolean runUpdateRichSconto = false;

	//07/09/2015:ABorsani:aggiunta per gestione variante
	public static boolean runVariantiOff = true;
    public static Set<Id> setIdVarianti  = new Set<Id>();

    //11/11/16:DTecci: creata variabile 
    public static boolean runInserimentoStatiMembri = true;

    //12/01/17:EScudo: creata variabile per bloccare il trigger CampaignMember_BD_Blocca_Cancellazione_Corsi_Formazione
    public static boolean runDeleteCampaignMember = true;

    //06/09/17:EScudo: creata variabile per bloccare il trigger CampaignMember_BD_Blocca_Cancellazione_Corsi_Formazione
    public static boolean runCaseCostiTktFromMerge = false;

    //Alberto 21.02.2012 - Progetti variabile per superamento test
    public static Boolean runTrigger = true;
    //07/02/2019:ABorsani:added for 
    public	static	boolean	bypassInactiveContact	=	false;

    //FTrap 20190919 - skip trigger per negoziazione
    public static Boolean skipForNegoziazione = false;
    public static Boolean skipForUpdateNegoziazione = false;
    public static Boolean skipForReopen = false;
    public static Boolean skipForUpsertOli = false;
    public static Boolean runTriggerRigheMDN = true;//BICSWITCHON
    public static Boolean runTriggerTrattative = true;//BICSWITCHON

    public static List<Id> mdnFatturatiValorizzatiInInsert = new List<Id>(); /*BICSWITCHON lista di controllo per non ricalcolare i fatturati delle righe mdn in insert*/
    public static List<Id> mdncheckCSFNProducts = new List<Id>(); /*BICSWITCHON lista di controllo per non ricalcolare */
    public static List<Id> mdncheckMr4Products = new List<Id>(); /*BICSWITCHON lista di controllo per non ricalcolare */

    //MRicotta BICSWITCHON POC3
    public static String OPP_RecordType_Cliente = 'Cliente';
    public static String OPP_RecordType_Lavoro = 'Lavoro';
    public static Boolean skipForAggCheckOpty = false; 
    public static Boolean skipForCloseOpty = false;

    //Mricotta bicswt-1268
    public static Boolean skipMergeDuplicate = false;
    public static Boolean skipDelete = false;



}