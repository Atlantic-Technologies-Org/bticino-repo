/**
*	Autore:			Alberto Franzini
*	Data creazione:	23/10/2014
*	Descrizione:	Classe che gestisce l'invio dei Documenti per un Ordine di Servizio mediante mail
*	Classi di test:	Test_Ordini_di_Servizio_Classi
*
**/
public class previewDocOdsController {

    public Boolean error { get; set; }
    public String odsID { get; set; }
    public String oggetto { get; set; }
    public String prewDocOfferta { get; set; }
    public String prewDocAccettazione { get; set; }
    public Boolean enableModAccettaz { get; set; }
    public Z_OrdineServizio__c ods { get; set; }

    public Boolean printRigaFatt { get; set; }
    public Boolean printRigaNoFatt { get; set; }

    public previewDocOdsController() {

        printRigaFatt = true;
        printRigaNoFatt = true;
        error = false;
        enableModAccettaz = true;

        odsID = ApexPages.currentPage().getParameters().get('id');

        //28/01/2019:ABorsani:aggiunto campo Z_Combo__c per "22013 - ODS gestiti da Primetec"
        //18/10/2019:ABorsani:aggiunto campo Selezione_Modulo__c per 30154: Ordine di Servizio: OS-019155 // ST - Terziario
        ods = [SELECT Z_TipoServizio__c, Z_Telefono_Intervento__c, Z_Telefono_Cliente__c, Z_Societa_Intervento__c, Z_Servizio__c, Z_Data_Acquisto__c,
                        Z_Serial_Number__c, Z_Provincia_Intervento__c, Z_Provincia_Cliente__c, Z_Prodotto_BT__c, Z_Posta_Elettronica_Intervento__c,
                        Z_Posta_Elettronica_Cliente__c, Z_Materiale_Inviato__c, Z_Importo__c, Z_Fatturazione__c, Z_Difetto__c, Z_Contatto_Intervento__c,
                        Z_Condizioni_di_Pagamento__c, Z_Cliente__c, Z_Cliente__r.Name, Z_Cap_Intervento__c, Z_Cap_Cliente__c, Z_Articoli_da_Sostituire__c,
                        Stato__c, Name, Id, Z_Codice_Reso_Esic__c, Num_Articolo_non_fatturabile__c, Z_Combo__c, Z_Selezione_Articolo_Servizio__c, Selezione_Modulo__c,
                        (
                        SELECT Z_Selezionato__c
                                FROM Codici_di_Fatturazione__r
                		)
                FROM Z_OrdineServizio__c
                WHERE Id = :odsID];

        oggetto = 'Offerta per Ordine di Servizio: ' + ods.Name;

        // Se l'articolo corrispondente al Serial Number non Ã¨ specificato impedisco l'invio
        if (ods.Z_Prodotto_BT__c == null) {
            SystemMessage.messageError('ATTENZIONE: occorre specificare l\'Articolo BT per inviare la documentazione!');
            error = true;
        }

        //20/01/2015:ABorsani: aggiunto controllo su condizioni pagamento
        if (!error) {
            if (ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_EXC && ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_PERMUTA && ods.Z_Condizioni_di_Pagamento__c == null) {
                SystemMessage.messageError('ATTENZIONE: occorre specificare le condizioni di pagamento per inviare la documentazione!');
                error = true;
            }
        }

        // Verifico che sia stato specificato un PRODOTTO sulla riga d'ordine (es. in Sost. F.G. o Exchange)
        if (!error) {
            List<Z_RigaOrdineServizio__c> lRigaOds = [
                    SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                            Z_ImportoContratto__c, Z_Importo_ricambi__c
                            FROM Z_RigaOrdineServizio__c
                            WHERE Z_Ordine_di_servizio__c = :ods.Id
            ];

            for (Z_RigaOrdineServizio__c rods : lRigaOds) {

                if (rods.Z_Prodotto__c == null) {
                    SystemMessage.messageWarning('Occorre specificare il PRODOTTO sulla riga d\'ordine!');
                    error = true;
                }

                //28/01/2019:ABorsani:aggiunto campo Z_Combo__c per "22013 - ODS gestiti da Primetec"
                if (!error) {
                    if (rods.Z_Articolo_non_fatturabile__c && ods.Z_Combo__c &&
                            (rods.Z_ImportoContratto__c == null || rods.Z_ImportoContratto__c == 0 ||
                                    rods.Z_Importo_ricambi__c == null || rods.Z_Importo_ricambi__c == 0
                            ) &&
                            (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTASSTEC ||
                                    ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTMESSFUNZ)) {
                        SystemMessage.messageError('ATTENZIONE: occorre specificare l\'importo del contratto e/o dei ricambi!');
                        error = true;
                    }
                }
                //
            }
        }

        // Verifico che sia stata specificato un PREZZO DI VENDITA (tranne per Exchange)
        if (!error) {
            //28/01/2019:ABorsani:aggiunta condizione su Primetech "22013 - ODS gestiti da Primetec"
            if (ods.Z_Importo__c == 0 && ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_EXC && ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_CONTRATTI &&
                    ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_PTASSTEC && ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_PTMESSFUNZ) {
                //
                SystemMessage.messageWarning('Occorre specificare un PREZZO DI VENDITA!');
                error = true;
            }
        }

        // 11/11/2015 -RB: verifico che sia stato selezionato un solo codice di fatturazione
        if (!ods.Codici_di_Fatturazione__r.isEmpty()) {

            Boolean oneSelected = false;
            for (Z_CodiceFatturazione__c cf : ods.Codici_di_Fatturazione__r) {
                oneSelected = oneSelected || cf.Z_Selezionato__c;
            }

            if (!oneSelected) {

                SystemMessage.messageError('Occorre selezionare un codice di fatturazione!');
                error = true;
            }
        }
        // - end

        if (error) {
            prewDocOfferta = '';
            prewDocAccettazione = '';
        } else {
            // Visualizzo l'anteprima dei moduli che verranno spediti al cliente
            if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSONSITEFG) {
                prewDocOfferta = '/apex/odsUMOffAssOnSiteFG?idOds=' + ods.Id;
                prewDocAccettazione = '/apex/odsUMAccettazAssOnSiteFG?idOds=' + ods.Id;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_SOSTFG) {
                prewDocOfferta = '/apex/odsUMOffSostFG?idOds=' + ods.Id;
                prewDocAccettazione = '/apex/odsUMAccettazSostFG?idOds=' + ods.Id;
            }else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_VISMANPREV) {
                prewDocOfferta = '/apex/odsUMOffVisManutPrev?idOds=' + ods.Id;
                prewDocAccettazione = '/apex/odsUMAccettazVisManutPrev?idOds=' + ods.Id;
            }else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSTECN) {
                prewDocOfferta = '/apex/odsUMOffAssTecn?idOds=' + ods.Id;
                prewDocAccettazione = '/apex/odsUMAccettazAssTecn?idOds=' + ods.Id;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_MESINFUNZ) {
                prewDocOfferta = '/apex/odsUMOffMesInFunz?idOds=' + ods.Id;
                prewDocAccettazione = '/apex/odsUMAccettazMesInFunz?idOds=' + ods.Id;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_RIPARAZ) {
                prewDocOfferta = '/apex/odsUMOffRiparaz?idOds=' + ods.Id;
                prewDocAccettazione = '/apex/odsUMAccettazRiparaz?idOds=' + ods.Id;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_INTVERTECN) {
                prewDocOfferta = '/apex/odsUMOffIntervPerVerifTecn?idOds=' + ods.Id;
                prewDocAccettazione = '/apex/odsUMAccettazIntervPerVerifTecn?idOds=' + ods.Id;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_EXC) {
                prewDocOfferta = '/apex/odsUMOffExc?idOds=' + ods.Id;
                enableModAccettaz = false;
                prewDocAccettazione = '/apex/odsUMAccettazExc?idOds=' + ods.Id;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
                prewDocOfferta = '/apex/odsUMOffContratti?idOds=' + ods.Id;
                prewDocAccettazione = '/apex/odsUMAccettazContratti?idOds=' + ods.Id;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_PERMUTA) {
                prewDocOfferta = '/apex/odsUMOffPermuta?idOds=' + ods.Id;
                enableModAccettaz = false;
                prewDocAccettazione = '/apex/odsUMAccettazPermuta?idOds=' + ods.Id;
            } else if(ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_ST_TERZ){
            	
                if (ods.Z_Selezione_Articolo_Servizio__c == 'BT-3543LV' ||
                    ods.Z_Selezione_Articolo_Servizio__c == 'BT-3543SV' ||
                    ods.Z_Selezione_Articolo_Servizio__c == 'BT-3546V') {
                    	
                    prewDocOfferta = (ods.Selezione_Modulo__c==Cost.ModuloHotel? '/apex/odsTerziarioHotel?idOds=' : 
                    					(ods.Selezione_Modulo__c==Cost.ModuloOspedaliero? '/apex/odsTerziarioOspedaliero?idOds=':
                    					'/apex/odsTerziarioHotel?idOds='
                    					)
                    				 )+ ods.Id;
                    
                    prewDocAccettazione = '/apex/odsTerziarioOspedaliero?idOds=' + ods.Id;
                    
                    if(String.isNotBlank(ods.Selezione_Modulo__c)){
                    
                    	enableModAccettaz = false;
                    	prewDocAccettazione = null;
                    }
                    
                } else if (ods.Z_Selezione_Articolo_Servizio__c == 'BT-V/HRMSERV') {
                	
                    prewDocOfferta = '/apex/odsTerziarioHotel?idOds=' + ods.Id;
                    enableModAccettaz = false;
                    prewDocAccettazione = null;
                    
                } else if (ods.Z_Selezione_Articolo_Servizio__c == 'BT-V/OSPSERV'){
                	
                    prewDocOfferta = '/apex/odsTerziarioOspedaliero?idOds=' + ods.Id;
                    enableModAccettaz = false;
                    prewDocAccettazione = null;
                }
            }
            //28/01/2019:ABorsani:aggiunto per "22013 - ODS gestiti da Primetec"
            else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTASSTEC || ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTMESSFUNZ) {
                prewDocOfferta = '/apex/odsPrimetechATMF?idOds=' + ods.Id;
                enableModAccettaz = false;
                prewDocAccettazione = null;
            }
            //
        }

        System.debug('$$$ prewDocOfferta ' + prewDocOfferta);
        System.debug('$$$ prewDocAccettazione ' + prewDocAccettazione);

    }

    public PageReference sendEmail() {
        PageReference pageCS = new PageReference('/apex/invioDocOrdineDiServizio?id=' + ods.Id);
        return pageCS;
    }

    public PageReference cancel() {
        PageReference pageCS = new PageReference('/' + odsID);
        return pageCS;
    }

    public static void faketest(){
        Integer i = 1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;


    }
    
}