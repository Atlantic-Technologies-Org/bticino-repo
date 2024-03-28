/*
*	Autore:			Andrea Borsani
*	Data creazione:	04/01/2012
*	Modifica:		-
*	Descrizione:	Genera le fatture relative al contact center
*					definite in una struttura gerarchica a 3 livelli:
*					1) Fattura CC
*					2) Macro voce CC
*					3) Riga dettaglio CC
*
*	Classi di test:	Test_FatturatoCC
*
*/
public class GeneraFattureCC {

    String codiceInit;    //Concatenazione anno-mese per impedire la creazione
    // di fatture CC nei mesi successivi a quello attuale
    Datetime dtPrevMonth;

    public String selectedYear { get; set; }
    public String selectedMonth { get; set; }

    public List<SelectOption> listMonths { get; set; }
    public List<SelectOption> listYears { get; set; }

    public Z_FatturaCC__c fattCC { get; set; }
    CostiCC__c costiCC;

    public Boolean isTest { get; set; }
    private User currUser;

    public GeneraFattureCC(ApexPages.StandardController controller) {
        isTest = false;
        dtPrevMonth = Datetime.now().addMonths(-1);
        selectedYear = dtPrevMonth.format('yyyy');
        selectedMonth = dtPrevMonth.format('MM');
        listMonths = PicklistUtilities.getMonths();
        listYears = getPreviousYears();
    }

    // PICKLIST SELEZIONE ANNO
    public List<SelectOption> getPreviousYears() {
        List<SelectOption> options = new List<SelectOption>();
        Integer year = dtPrevMonth.year();

        //Mostra gli ultimi 4 anni
        for (Integer i = 0; i <= 3; i++) {
            options.add(new SelectOption(String.valueOf(year - i), String.valueOf(year - i)));
        }

        return options;
    }

    public PageReference generaFattureCC() {

        PageReference retPage;
        Savepoint sp;

        //02/05/2012:ABorsani: recupero l'email di chi sta eseguendo l'operazione
        currUser = [SELECT	Id,Email,Z_BypassLookupFilter__c
					FROM	User
					WHERE	Id = :UserInfo.getUserId()];
					
        try {

            costiCC = CostiCC__c.getInstance();

			//01/04/2019:ABorsani:aggiunto per 24583 - Errore in fatturazione ticket
			Map<Id, CostiCC__c>	mapCostiCS	= new Map<Id, CostiCC__c>();
			
			List<CostiCC__c>	listCostiCC	=	[select	id, SetupOwnerId, isBackOffice__c
												from	CostiCC__c];
			
			for(CostiCC__c costiCS: listCostiCC){
			
				mapCostiCS.put(costiCS.SetupOwnerId, costiCS);
			}
			//
			
            codiceInit = selectedYear + selectedMonth;
            fattCC = new Z_FatturaCC__c(Z_Anno__c = selectedYear, Z_Mese__c = selectedMonth,
                    Z_CodicePeriodo__c = codiceInit, Z_NumOrdine__c = costiCC.NumOrdine__c,
                    Name = selectedYear + '/N° ' + costiCC.NumOrdine__c + ' - ' + selectedMonth);

            //02/05/2012:ABorsani: aggiorno sull'utente il flag Z_BypassLookupFilter__c
            //	affinché i filtri di lookup siano ignorati
            currUser.Z_BypassLookupFilter__c = true;
            update currUser;

            Map<String, Map<String, Z_Caso_Costi__c>> mapTipoTar_Descr = new Map<String, Map<String, Z_Caso_Costi__c>>();
            Map<String, Map<String, Z_Caso_Costi__c>> mapVoceSpesa_Descr = new Map<String, Map<String, Z_Caso_Costi__c>>();

            //21/03/2013:ABorsani: gestione oggetti da fatturare
            Map<Id, Z_Caso_Costi__c> mapCasoCosti = new Map<Id, Z_Caso_Costi__c>(
											            [SELECT Id,RecordTypeId,Z_CostiTicket_CodSocieta__c,Z_CostiTicket_Valore__c,
										                        Z_CostoTicket_Descrizione__c,Z_InsQta__c,Z_InsTotale__c,Z_TipoTariffa__c,
										                        (SELECT	Oggetto_Tkt__c
										                 		FROM	Costi_Oggetti__r
										                 		WHERE	Z_DaFatturare__c = TRUE)
										                FROM Z_Caso_Costi__c
										                ORDER BY RecordTypeId, Z_TipoTariffa__c, Z_CostoTicket_Descrizione__c]);

            List<String> listCaseOrigin = new List<String>();

            List<Z_CostoCasoOrigine__mdt> listCccMdt = [SELECT	Id, Z_Origine__c
									                    FROM	Z_CostoCasoOrigine__mdt
									                    WHERE	Z_Attiva__c = TRUE];
									                            
            for (Z_CostoCasoOrigine__mdt cccMdt : listCccMdt) {
                listCaseOrigin.add(cccMdt.Z_Origine__c);
            }

            List<Z_Riga_FatturaCC__c> listRigaFattCC_Tkt = new List<Z_Riga_FatturaCC__c>();
            List<Z_Riga_FatturaCC__c> listRigaFattCC_Spesa = new List<Z_Riga_FatturaCC__c>();
            Map<String, Map<String, Z_Caso_CostoOggetto__c>> mapCosto_OggTkt = new Map<String, Map<String, Z_Caso_CostoOggetto__c>>();

            //Recupero l'elenco delle macrovoci
            for (Z_Caso_Costi__c casoCosto : mapCasoCosti.values()) {
                if (casoCosto.RecordTypeId == costiCC.RT_TariffaTicket__c) {    //Costruzione mappa per tariffa ticket
                    if (!mapTipoTar_Descr.containsKey(casoCosto.Z_TipoTariffa__c)) { //Creo la macrovoce e la descrizione
                        mapTipoTar_Descr.put(casoCosto.Z_TipoTariffa__c, new Map<String, Z_Caso_Costi__c>{casoCosto.Z_CostoTicket_Descrizione__c => casoCosto});
                        listRigaFattCC_Tkt.add(new Z_Riga_FatturaCC__c(Name = casoCosto.Z_TipoTariffa__c));
                    } else {   //Aggiungo una nuova descrizione
                        mapTipoTar_Descr.get(casoCosto.Z_TipoTariffa__c).put(casoCosto.Z_CostoTicket_Descrizione__c, casoCosto);
                    }

                    //21/03/2013:ABorsani: gestione voci dettaglio da fatturare
                    for (Z_Caso_CostoOggetto__c costoOgg : casoCosto.Costi_Oggetti__r) {
                        if (!mapCosto_OggTkt.containsKey(casoCosto.Z_CostoTicket_Descrizione__c)) {
                            mapCosto_OggTkt.put(casoCosto.Z_CostoTicket_Descrizione__c, new Map<String, Z_Caso_CostoOggetto__c>{costoOgg.Oggetto_Tkt__c => costoOgg});
                        } else {
                            mapCosto_OggTkt.get(casoCosto.Z_CostoTicket_Descrizione__c).put(costoOgg.Oggetto_Tkt__c, costoOgg);
                        }
                    }

                } else if (casoCosto.RecordTypeId == costiCC.RT_VoceSpesa__c) {    //Costruzione mappa per voce spesa
                    if (!mapVoceSpesa_Descr.containsKey(casoCosto.Z_TipoTariffa__c)) { //Creo la macrovoce e la descrizione
                        mapVoceSpesa_Descr.put(casoCosto.Z_TipoTariffa__c, new Map<String, Z_Caso_Costi__c>{casoCosto.Z_CostoTicket_Descrizione__c => casoCosto});
                        listRigaFattCC_Spesa.add(new Z_Riga_FatturaCC__c(Name = casoCosto.Z_TipoTariffa__c));
                    } else {   //Aggiungo una nuova descrizione
                        mapVoceSpesa_Descr.get(casoCosto.Z_TipoTariffa__c).put(casoCosto.Z_CostoTicket_Descrizione__c, casoCosto);
                    }
                }
            }


            Z_Riga_FatturaCC_DTL__c tmpRigaDtl;

            sp = Database.setSavepoint();
            //Inserimento fattura
            insert fattCC;

            //Preparazione inserimento macrovoci fattura
            for (Z_Riga_FatturaCC__c rigaFattCC : listRigaFattCC_Tkt) {
                rigaFattCC.Z_FatturaCC__c = fattCC.Id;
            }

            //Verifico la presenza delle macrovoci di tariffa Ticket
            if (!listRigaFattCC_Tkt.isEmpty()) {

                //Inserimento macrovoci fattura
                insert listRigaFattCC_Tkt;

                // Estraggo i ticket secondo i seguenti criteri:
                // 1)data chiusura  nel mese di interesse
                // 2)Categoria diversa da “STC FTC-CAT”
                // 3)non creati e chiusi da utenti di tipo STC

                Datetime dtFilterStart = Date.newInstance(Integer.valueOf(selectedYear), Integer.valueOf(selectedMonth), 1);
                Datetime dtFilterEnd = dtFilterStart.addMonths(1);
                System.debug('##### ' + dtFilterStart);
                System.debug('##### ' + dtFilterEnd);

                List<Case> listTkt;

                //20/11/2018:ABorsani:qualora non ci siano origini abilitate, ovvero si intende non estrarre tkt, la query viene evitata
                if (!listCaseOrigin.isEmpty()) {
                    listTkt	=	[SELECT	Id, ClosedDate, Origin, Z_Caso_Servizio__c, Status, Z_Caso_Oggetto__c, Z_Tariffa_Tkt__c,
                    					Z_NumQuadriLoc__c,Z_Riga_FatturaCC_DTL__c, OwnerId, Owner.Profile.Name,
	                                    CreatedBy.Profile.Name
								FROM	Case
                                WHERE	ClosedDate >= :dtFilterStart AND
									 	ClosedDate < :dtFilterEnd AND
										Z_Caso_Oggetto__c NOT IN (:Cost.TktSubject_AttivSitoProf, :Cost.TktSubject_RegistrSitoProf) AND
										LastModifiedBy.Name <> :Cost.user_WebServ
	                                    //20/06/2017:ABorsani: esclusione anche ticket "App Eliot"
	                                    //20/11/2018:ABorsani: estrazione tkt aventi origine indicata su custom setting
	                                    //and Origin NOT IN (:Cost.TktOrigin_STC, :Cost.TktOrigin_AppEliot)
	                                    AND Origin IN :listCaseOrigin
	                                    //
	                                    AND IsClosed = TRUE
                                        //BICSWT-1400 Esclusione Scandenza Contratto (con nuovo campo NoFatturazione__c
                                        AND NoFatturazione__c = FALSE
	                                    AND Z_Riga_FatturaCC_DTL__c = NULL //Includo solo coloro che non risultano associati a una fattura CC
                            	FOR UPDATE];
                            	
                    //20/11/2018:ABorsani:qualora non ci siano origini abilitate, ovvero si intende non estrarre tkt, la query viene evitata
                } else {
                    listTkt = new List<Case>();
                }

                List<Z_Riga_FatturaCC_DTL__c> listRigaTipoTar = new List<Z_Riga_FatturaCC_DTL__c>();

                //Definisco le strutture dati per raggruppare le tariffe Tkt di tipo Internet
                List<Z_Riga_FatturaCC_DTL__c> listRigaTipoTarInternet = new List<Z_Riga_FatturaCC_DTL__c>();
                Map<String, Z_Riga_FatturaCC_DTL__c> mapTipoTarInternet = new Map<String, Z_Riga_FatturaCC_DTL__c>();
                List<String> listTipoTarInternet = new List<String>();
                Map<String, List<Case>> mapInternetTkt = new Map<String, List<Case>>();    //Contiene le relazioni delle tariffe con i ticket internet

                //Definisco le strutture dati per raggruppare le tariffe Tkt di tipo Telefono
                List<Z_Riga_FatturaCC_DTL__c> listRigaTipoTarTelefono = new List<Z_Riga_FatturaCC_DTL__c>();
                Map<String, Z_Riga_FatturaCC_DTL__c> mapTipoTarTelefono = new Map<String, Z_Riga_FatturaCC_DTL__c>();
                List<String> listTipoTarTelefono = new List<String>();
                Map<String, List<Case>> mapTelefonoTkt = new Map<String, List<Case>>(); //Contiene le relazioni delle tariffe con i ticket telefono

                //Scorro le macrovoci per creare i dettagli
                for (Z_Riga_FatturaCC__c rigaFattCC : listRigaFattCC_Tkt) {    //Ad oggi il ciclo verrà eseguito per una sola macrovoce

                    //Recupero l'elenco delle voci di costo
                    for (Z_Caso_Costi__c casoCosto : mapTipoTar_Descr.get(rigaFattCC.Name).values()) {

                        //system.debug('$$$ casoCosto '+casoCosto);

                        if (casoCosto.Z_CostoTicket_Descrizione__c.startsWith(Cost.CasoCosto_TktTariffa)) {
                            //Voce di costo di tipo Tariffa, ad es. "Tariffa tkt 10",
                            //suddivisa in tipo "Internet" e "Telefonica"

                            listTipoTarInternet.add(casoCosto.Z_CostoTicket_Descrizione__c);
                            mapInternetTkt.put(casoCosto.Z_CostoTicket_Descrizione__c, new List<Case>());

                            listTipoTarTelefono.add(casoCosto.Z_CostoTicket_Descrizione__c);
                            mapTelefonoTkt.put(casoCosto.Z_CostoTicket_Descrizione__c, new List<Case>());

                            //Definisco il dettaglio della macrovoce per la tariffa "Internet"
                            tmpRigaDtl = new Z_Riga_FatturaCC_DTL__c();
                            tmpRigaDtl.Name = Cost.TktTariffa_Internet + casoCosto.Z_CostoTicket_Descrizione__c;
                            tmpRigaDtl.Z_Riga_FatturaCC__c = rigaFattCC.Id;
                            tmpRigaDtl.Z_Tariffa__c = casoCosto.Z_CostiTicket_Valore__c;

                            if (casoCosto.Z_InsQta__c == Cost.InsQty_1) {
                                tmpRigaDtl.Z_Qta__c = 1;
                            } else {
                                tmpRigaDtl.Z_Qta__c = 0;
                            }

                            tmpRigaDtl.Z_Totale__c = 0;

                            mapTipoTarInternet.put(casoCosto.Z_CostoTicket_Descrizione__c, tmpRigaDtl);

                            //Definisco il dettaglio della macrovoce per la tariffa "Telefonica"
                            tmpRigaDtl = tmpRigaDtl.clone();
                            tmpRigaDtl.Name = Cost.TktTariffa_Telefonico + casoCosto.Z_CostoTicket_Descrizione__c;
                            mapTipoTarTelefono.put(casoCosto.Z_CostoTicket_Descrizione__c, tmpRigaDtl);

                        } else {    //Dettaglio Ticket non riferito a tariffe (es. Canone gestione CC)

                            tmpRigaDtl = new Z_Riga_FatturaCC_DTL__c();
                            tmpRigaDtl.Name = casoCosto.Z_CostoTicket_Descrizione__c;
                            tmpRigaDtl.Z_Riga_FatturaCC__c = rigaFattCC.Id;
                            tmpRigaDtl.Z_Tariffa__c = casoCosto.Z_CostiTicket_Valore__c;

                            if (casoCosto.Z_InsQta__c == Cost.InsQty_1) {
                                tmpRigaDtl.Z_Qta__c = 1;
                            } else {
                                tmpRigaDtl.Z_Qta__c = 0;
                            }

                            tmpRigaDtl.Z_Totale__c = (tmpRigaDtl.Z_Tariffa__c != null ? tmpRigaDtl.Z_Tariffa__c : 0) * tmpRigaDtl.Z_Qta__c;
                            listRigaTipoTar.add(tmpRigaDtl);
                        }
                    }
                }

                Boolean inoltrato	= false,
						isValid		= false;
						
                Decimal qtaTkt = 0;
                
                String profileIdOpen, ownerProfileId, ownerId, userIdOpen;
				boolean isBackOffice, isBoProfileIdOpen,isBoOwnerProfileId, isBoUserIdOpen, isBoOwnerId;

                for (Case tkt : listTkt) {

                    inoltrato	= false;
                    isValid		= false;
                    
                    //Determino la categoria dell'utente che ha creato/chiuso il tkt
                    profileIdOpen		= tkt.CreatedBy.ProfileId;
                    ownerProfileId		= tkt.Owner.ProfileId;
                    userIdOpen			= tkt.CreatedById;
                    ownerId				= tkt.OwnerId;
                    
					//01/04/2019:ABorsani:modificata per 24583 - Errore in fatturazione ticket
                    //Boolean isBackOffice = (CostiCC__c.getInstance(profileIdOpen).isBackOffice__c && CostiCC__c.getInstance(ownerProfileId).isBackOffice__c) ||
                    //        (CostiCC__c.getInstance(userIdOpen).isBackOffice__c && CostiCC__c.getInstance(ownerId).isBackOffice__c);
                    isBoProfileIdOpen	=	mapCostiCS.containsKey(profileIdOpen)	&& mapCostiCS.get(profileIdOpen).isBackOffice__c;
                    isBoOwnerProfileId	=	mapCostiCS.containsKey(ownerProfileId)	&& mapCostiCS.get(ownerProfileId).isBackOffice__c;
                    isBoUserIdOpen		=	mapCostiCS.containsKey(userIdOpen)		&& mapCostiCS.get(userIdOpen).isBackOffice__c;
                    isBoOwnerId			=	mapCostiCS.containsKey(ownerId)			&& mapCostiCS.get(ownerId).isBackOffice__c;
                    
					isBackOffice	=	(isBoProfileIdOpen && isBoOwnerProfileId) ||
										(isBoUserIdOpen && isBoOwnerId);
					//
					
                    if (isBackOffice) { //Creato e chiuso da profilo BO
                        inoltrato	= false;
                        isValid		= false;
                    } else {
                    
                    	//01/04/2019:ABorsani:modificata per 24583 - Errore in fatturazione ticket	
                        //inoltrato	= CostiCC__c.getInstance(ownerProfileId).isBackOffice__c || CostiCC__c.getInstance(isBoOwnerId).isBackOffice__c;
                        inoltrato	= isBoOwnerProfileId || isBoOwnerId;
                        //
                        
                        isValid		= true;
                    }
                    
                    //************* Qualora il ticket debba essere considerato allora lo conteggio nella fatturazione
                    if (isValid) {
                        //21/03/2013:ABorsani: gestione dettagli macrovoce da fatturare
                        if (mapCosto_OggTkt.containsKey(tkt.Z_Tariffa_Tkt__c)) {

                            //Verifico se l'oggetto tkt debba essere considerato per la fatturazione
                            if (mapCosto_OggTkt.get(tkt.Z_Tariffa_Tkt__c).containsKey(tkt.Z_Caso_Oggetto__c)) {
                                if (!inoltrato) { //Il ticket è stato chiuso da un profilo qualsiasi

                                    //02/02/2022: replaced for BICSWT-1277 Errore calcolo Fatturazione ticket mese di gennaio
                                    //if (tkt.Z_Tariffa_Tkt__c == Cost.CasoCosto_TktTariffa18 && tkt.Z_Caso_Oggetto__c == Cost.TktSubject_PrevQuadro) {
                                    if (tkt.Z_Tariffa_Tkt__c == Cost.CasoCosto_TktTariffaQuadro && tkt.Z_Caso_Oggetto__c == Cost.TktSubject_PrevQuadro) {
                                        qtaTkt = tkt.Z_NumQuadriLoc__c != null ? tkt.Z_NumQuadriLoc__c : 1;
                                    } else {
                                        qtaTkt = 1;
                                    }

                                    if (tkt.Origin == Cost.TktOrigin_Internet) {
                                        if (mapInternetTkt.containsKey(tkt.Z_Tariffa_Tkt__c)) {

                                            mapInternetTkt.get(tkt.Z_Tariffa_Tkt__c).add(tkt); //Aggiungo il tkt per la singola tariffa
                                            mapTipoTarInternet.get(tkt.Z_Tariffa_Tkt__c).Z_Qta__c += qtaTkt;    //Aggiungo la quantita
                                        }
                                    } else {
                                        //Ticket telefonico
                                        if (mapTelefonoTkt.containsKey(tkt.Z_Tariffa_Tkt__c)) {

                                            mapTelefonoTkt.get(tkt.Z_Tariffa_Tkt__c).add(tkt); //Aggiungo il tkt per la singola tariffa
                                            mapTipoTarTelefono.get(tkt.Z_Tariffa_Tkt__c).Z_Qta__c += qtaTkt;    //Aggiungo la quantita
                                        }
                                    }
                                } else {    //Il ticket è stato chiuso da uno dei profili specificati
                                    qtaTkt = 1;
                                    if (tkt.Origin == Cost.TktOrigin_Internet) {
                                        if (mapInternetTkt.containsKey(Cost.CasoCosto_TktTariffa4)) {
                                            mapInternetTkt.get(Cost.CasoCosto_TktTariffa4).add(tkt);
                                            mapTipoTarInternet.get(Cost.CasoCosto_TktTariffa4).Z_Qta__c += qtaTkt;    //Aggiungo la quantita
                                        }
                                    } else    //Il ticket viene catalogato come Telefonico
                                            if (mapTelefonoTkt.containsKey(Cost.CasoCosto_TktTariffa4)) {
                                                mapTelefonoTkt.get(Cost.CasoCosto_TktTariffa4).add(tkt);
                                                mapTipoTarTelefono.get(Cost.CasoCosto_TktTariffa4).Z_Qta__c += qtaTkt;    //Aggiungo la quantita
                                            }
                                }
                            }
                        }
                    }
                }
                //Scorro l'elenco delle tariffe Internet e Telefono
                for (String tariffa : listTipoTarInternet) {
                    tmpRigaDtl = mapTipoTarInternet.get(tariffa);
                    tmpRigaDtl.Z_Totale__c = (tmpRigaDtl.Z_Tariffa__c != null ? tmpRigaDtl.Z_Tariffa__c : 0) * tmpRigaDtl.Z_Qta__c;
                    listRigaTipoTarInternet.add(tmpRigaDtl);
                }

                for (String tariffa : listTipoTarTelefono) {
                    //Calcolo il totale della tariffa e preparo la lista da inserire
                    tmpRigaDtl = mapTipoTarTelefono.get(tariffa);
                    tmpRigaDtl.Z_Totale__c = (tmpRigaDtl.Z_Tariffa__c != null ? tmpRigaDtl.Z_Tariffa__c : 0) * tmpRigaDtl.Z_Qta__c;
                    listRigaTipoTarTelefono.add(tmpRigaDtl);
                }

                //Inserimento righe dettaglio fattura
                if (!listRigaTipoTarInternet.isEmpty()) {
                    listRigaTipoTar.addAll(listRigaTipoTarInternet);
                }

                if (!listRigaTipoTarTelefono.isEmpty()) {
                    listRigaTipoTar.addAll(listRigaTipoTarTelefono);
                }

                if (!listRigaTipoTar.isEmpty()) {

                    //Inserimento voci dettaglio di tipo "Tariffa tkt"
                    insert listRigaTipoTar;
                    Map<Id, Case> mapTktTariffe = new Map<Id, Case>();

                    //Associazione ticket - tariffe Internet
                    for (String tariffa : listTipoTarInternet) {
                        tmpRigaDtl = mapTipoTarInternet.get(tariffa);
                        for (Case tkt : mapInternetTkt.get(tariffa)) {
                            mapTktTariffe.put(tkt.Id, new Case(Id = tkt.Id, Z_Riga_FatturaCC_DTL__c = tmpRigaDtl.Id));
                        }
                    }

                    //Associazione ticket - tariffe Telefono
                    for (String tariffa : listTipoTarTelefono) {
                        tmpRigaDtl = mapTipoTarTelefono.get(tariffa);
                        for (Case tkt : mapTelefonoTkt.get(tariffa)) {
                            mapTktTariffe.put(tkt.Id, new Case(Id = tkt.Id, Z_Riga_FatturaCC_DTL__c = tmpRigaDtl.Id));
                        }
                    }

                    if (!mapTktTariffe.isEmpty()) {
                        System.debug('$$$ mapTktTariffe.size() ' + mapTktTariffe.size());
                        Database.executeBatch(new Batch_FattureCC(mapTktTariffe, fattCC));
                    }
                }
            }

            //Gestione macrovoci di tipo "Voce di spesa"
            for (Z_Riga_FatturaCC__c rigaFattCC : listRigaFattCC_Spesa) {
                rigaFattCC.Z_FatturaCC__c = fattCC.Id;
            }

            //Verifico la presenza delle macrovoci di Voce di Spesa
            if (!listRigaFattCC_Spesa.isEmpty()) {

                //Inserimento macrovoci di spesa
                insert listRigaFattCC_Spesa;

                List<Z_Riga_FatturaCC_DTL__c> listRigaDtl = new List<Z_Riga_FatturaCC_DTL__c>();

                //Scorro le macrovoci per creare i dettagli
                for (Z_Riga_FatturaCC__c rigaFattCC : listRigaFattCC_Spesa) {

                    //Recupero l'elenco delle voci
                    for (Z_Caso_Costi__c casoCosto : mapVoceSpesa_Descr.get(rigaFattCC.Name).values()) {

                        tmpRigaDtl = new Z_Riga_FatturaCC_DTL__c();
                        tmpRigaDtl.Name = casoCosto.Z_CostoTicket_Descrizione__c;
                        tmpRigaDtl.Z_Riga_FatturaCC__c = rigaFattCC.Id;
                        tmpRigaDtl.Z_Tariffa__c = casoCosto.Z_CostiTicket_Valore__c;

                        if (casoCosto.Z_InsQta__c == Cost.InsQty_1) {
                            tmpRigaDtl.Z_Qta__c = 1;
                        } else {
                            tmpRigaDtl.Z_Qta__c = 0;
                        }

                        tmpRigaDtl.Z_Totale__c = (tmpRigaDtl.Z_Tariffa__c != null ? tmpRigaDtl.Z_Tariffa__c : 0) * tmpRigaDtl.Z_Qta__c;
                        listRigaDtl.add(tmpRigaDtl);

                    }
                }

                if (!listRigaDtl.isEmpty()) {
                    insert listRigaDtl;
                }
            }

            sendResultEmail(true, null);

            retPage = new PageReference('/apex/FatturaCCEditor?Id=' + fattCC.Id);
            retPage.setRedirect(true);

        } catch (Exception e) {

            System.debug('$$$ exception ' + e);
            if (sp != null) {
                Database.rollback(sp);
            }

            sendResultEmail(false, e);

            retPage = null;
            SystemMessage.messageError('' + e);
        }

        return retPage;
    }

    //02/05/2012:ABorsani: invia un email all'utente che ha eseguito la generazione della fatturazione CC
    private void sendResultEmail(Boolean success, Exception e) {

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new List<String>{
                currUser.Email
        });
        mail.setSenderDisplayName(success ? 'BIC- Generazione Fattura CC' : 'BIC- errore generazione Fattura CC');
        mail.setSubject('Generazione Fattura CC ' + costiCC.NumOrdine__c + (success ? ' completata' : ' NON completata.'));
        mail.setPlainTextBody((success ? 'Generazione Fattura CC ' + costiCC.NumOrdine__c + ' eseguita con successo' :
                'La fattura in oggetto non è stata generata per il seguente motivo: ' + e));
        mail.setUseSignature(false);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{
                mail
        });
    }

}