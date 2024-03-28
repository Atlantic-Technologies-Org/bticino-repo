/**
*   Autore:         Francesco Galimberti
*   Data creazione: 12/07/2012
*   Descrizione:    Registra il feedback della richiesta preventivo
*   
*   Modifica:       06/11/2012:ABorsani: previsto filtro stati rich. prev. e definizione stati feedback
*                   12/12/2012:ABorsani: gestione perdita e revisione richiesta preventivo
*
**/
public class RichiestaPrev_registraFeedback {
    
    public  Z_RichiestaPreventivo__c    richPrev    {get;set;}
    public  Z_RichiestaPreventivo__c    tmpRichPrev {get;set;}
    public  List<Z_Offerta__c>          vOfferte    {get;set;}
    public  List<CustomOfferta>         listCustOff {get;set;}

    //01/10/2013:ABorsani: rimosso temporaneamente stato "Accettata senza trattativa"
    final   List<String>                vStatiAmmessi   = new List<String>{Cost.RP_STAGE_RICH_REVISIONE, /*Cost.RP_STAGE_ACCETTATA_NOTRATT,*/
                                                                           Cost.RP_STAGE_ACCETTATA_TRATT, Cost.RP_STAGE_PERSA};
    
    Set<String> setStatiAmmessi = new Set<String>();
    
    Id      richPrevId;
    
    public List<SelectOption>           listSelStato    {get; set;}
    public String                       selStato        {get; set;}
    public boolean                      lockFeedback    {get; set;}                 
    public boolean						showFeedbackOff	{get; set;}
    
    public Z_Offerta__c					offQuadri 		{get;set;}
    
    public RichiestaPrev_registraFeedback(ApexPages.StandardController stdCtrl){
        
        richPrevId = stdCtrl.getId();
        
        try{
            
            //17/09/2013:ABorsani:aggiunta verifica presenza di preventivi quadro
	        richPrev = [select id, Z_Stato__c, Z_Motivo__c, 
	        					(select id, Z_Num_QMC__c from Offerte__r 
	        					 where Z_Stato__c=:Cost.OFFERTA_STAGE_InOfferta and
	        					 		Z_Tipo__c=:Cost.RP_SISTEMA_QUADRI
	        					 )
	                    from Z_RichiestaPreventivo__c 
	                    where id= :richPrevId];

            tmpRichPrev = new Z_RichiestaPreventivo__c();
            
            listCustOff = new List<CustomOfferta>{};
            listSelStato = new List<SelectOption>{new SelectOption('-1','-- Seleziona Valore --')};
            for(String stato: vStatiAmmessi)
                listSelStato.add(new SelectOption(stato,stato));
            
            //Consento la modifica del feedback solo se lo stato della rich. prev. e'
            // tra quelli ammessi
            if(richPrev.Z_Stato__c==Cost.RP_STAGE_APPROVATA)
                lockFeedback = false;
            else{
            
                lockFeedback = true;
                
                setStatiAmmessi.addAll(vStatiAmmessi);
                
                checkStato();   
            }
               
            loadFeedbackCliente(); 
            
        }catch(Exception e){
            
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }
        
    }
    
    public PageReference confermaFeedback(){
        
        PageReference retPage;
        Savepoint sp;
        
        try{
            
            richPrev = [select id,Z_Stato__c,Z_Motivo__c,
            					(select id, Z_Num_QMC__c from Offerte__r 
	        					 where Z_Stato__c=:Cost.OFFERTA_STAGE_InOfferta and
	        					 		Z_Tipo__c=:Cost.RP_SISTEMA_QUADRI
	        					 ) 
                        from Z_RichiestaPreventivo__c 
                        where id= :richPrevId for update];
            loadFeedbackCliente();
            
            //Controllo che lo stato della rich. prev. non sia stato modificato nel frattempo
            if(checkStato()){
                
                if(selStato!='-1'){
                    
                    List<Z_Offerta__c> listOffUpd = new List<Z_Offerta__c>();
                    boolean motivoRequired = false;
                    boolean isRevisione = false;
                    
                    if(selStato==Cost.RP_STAGE_RICH_REVISIONE){	//Richiesta Revisione

                        isRevisione = true;
                        
                        //Recupero le offerte in stato "In offerta" e verifico che non sia cambiato il
                        //loro stato
                        Map<Id,Z_Offerta__c> mapOff = new Map<Id,Z_Offerta__c>(
                                                        [Select Id, Z_Stato__c, Z_Preventivista__c
                                                        From Z_Offerta__c
                                                        where Z_Richiesta_Preventivo__c=:richPrev.Id and 
                                                                Z_Stato__c=:Cost.OFFERTA_STAGE_InOfferta
                                                        for update]);
                                                        
                        Z_Offerta__c tempOff, feedOff, newOff;
                        
                        for(CustomOfferta cOff: listCustOff){
                            
                            tempOff = cOff.off;
                            feedOff = mapOff.get(tempOff.Id);
                            
                            if(feedOff==null)
                                throw new myException('E\' stato modificato lo stato su almeno una '+SObjectType.Z_Offerta__c.getLabel()+
                                                      '.Ricaricare la pagina.');
                            else{
                                
                                //Verifico se le offerte escluse hanno il motivo valorizzato
                                
                                if(tempOff.Z_Motivo__c==null || tempOff.Z_Motivo__c.trim()==''){
                                    
                                    tempOff.Z_Motivo__c.addError(Label.SpecifyValue);
                                    motivoRequired = true;
                                }else{
                                    //Motivo specificato: aggiorno le offerte eventualmente da revisionare 
                                    //per ulteriori elaborazioni
                                    
                                    newOff = new Z_Offerta__c(Id=tempOff.Id, Z_Motivo__c = tempOff.Z_Motivo__c);
                                    
                                    if(cOff.selectedVal==Label.Excluding) //Preventivo di sistema escluso
                                        newOff.Z_Stato__c = Cost.OFFERTA_STAGE_PERSA;
                                    else{
                                        
                                        newOff.Z_Stato__c           	= Cost.OFFERTA_STAGE_CHIUSA_REVISIONE;
                                        
                                        //Imposto il flag a true se è stata scelata la revisione commerciale/tecnica
                                        newOff.Z_RevisioneComm__c   	= (cOff.selectedVal==Label.Revising_Comm);
                                        newOff.Z_RevisioneTecnica__c	= (cOff.selectedVal==Label.Revising_Tech);
                                    }
                                    
                                    listOffUpd.add(newOff);
                                
                                }
                            } //if(feedOff==null)
                        } //for(CustomOfferta cOff: listCustOff)
                    } //if(selStato=='Richiesta Revisione')
                    
                    if(!motivoRequired){
                        
                        boolean setFeedbackCliente = (showFeedbackOff && (selStato==Cost.RP_STAGE_ACCETTATA_TRATT || selStato==Cost.RP_STAGE_ACCETTATA_NOTRATT));
                        
                        //17/09/2013:ABorsani: aggiunto criterio per feedback cliente
                        if(isRevisione || setFeedbackCliente)
                            sp = Database.setSavepoint();
                        
                        //Aggiornamento stato richiesta preventivo
                        richPrev.Z_Stato__c     = selStato;
                        richPrev.Z_Motivo__c    = tmpRichPrev.Z_Motivo__c;
                        //system.debug('$$$ richPrev '+richPrev);
                        update richPrev;
                        
                        if(setFeedbackCliente){	//Impostazione del feedback sulla relativa offerta Quadri
                        	
                        	Z_Offerta__c tmpOff =[select id,Z_FeedbackCliente__c from Z_Offerta__c where id=:offQuadri.Id for update];
                        	tmpOff.Z_FeedbackCliente__c = offQuadri.Z_FeedbackCliente__c;
                        	update tmpOff;
                        }
                        
                        if(isRevisione){
                            
                            //Aggiornamento offerte eventualmente da revisionare nei nuovi stati
                            if(!listOffUpd.isEmpty())
                                update listOffUpd;
                                
                                
                            //************ Generazione nuovo preventivo tramite batch apex ***************
                            Batch_RevisioneRichPrev brrp = new Batch_RevisioneRichPrev(richPrev.Id);
                            //Il batch opera sui gruppi delle offerte da revisionare
                            database.executeBatch(brrp,1);
                            
                        } //if(isRevisione)
                            
                        lockFeedback = true;
                        
                        retPage = (selStato== Cost.RP_STAGE_ACCETTATA_TRATT)?
                             			new PageReference('/apex/RichiestaPrev_CreaOpportunity?id='+richPrev.Id):
                            			SystemMessage.messageConfirm('Feedback impostato con successo');
                            
                    } //if(!motivoRequired)
                }else
                    SystemMessage.messageError('Selezionare un feedback valido');
                
                
            } //if(checkStato())
            
        }catch(Exception e){
            
            if(sp!=null)
                Database.rollback(sp);
            
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }
        
        return retPage;
    }
    
    //Controlla se il feedback sia stato impostato
    boolean checkStato(){
        
        boolean retVal=true;
        lockFeedback = false; 
        
        if(setStatiAmmessi.contains(richPrev.Z_Stato__c)){
        
            retVal = false;
            lockFeedback = true;            
            SystemMessage.messageWarning('La conferma del feedback è consentita solo quando lo stato corrisponde ad '+
                                        '['+Cost.RP_STAGE_APPROVATA+']. Stato attuale:['+richPrev.Z_Stato__c+']'+
                       (!richPrev.Offerte__r.isEmpty() && (richPrev.Z_Stato__c ==Cost.RP_STAGE_ACCETTATA_TRATT || richPrev.Z_Stato__c==Cost.RP_STAGE_ACCETTATA_NOTRATT)?
                       		', '+Z_Offerta__c.Z_FeedbackCliente__c.getDescribe().getLabel() +' ['+(richPrev.Offerte__r[0].Z_Num_QMC__C>0? Cost.OFFERTA_FEEDBACK_ACQ_QMC : Cost.OFFERTA_FEEDBACK_ACQ_MATERIALE)+']'
                       	:'')
                       );
        }
        
        return retVal;
    }
    
    //17/09/2013:ABorsani: creato metodo per verificare se sia necessario mostrare il campo sempre in lettura
    void loadFeedbackCliente(){
    	
        showFeedbackOff = !richPrev.Offerte__r.isEmpty() && (selStato==Cost.RP_STAGE_ACCETTATA_TRATT || selStato==Cost.RP_STAGE_ACCETTATA_NOTRATT);

    	//Se non ci sono anomalie, viene sempre restituita un'offerta quadri
    	if(showFeedbackOff){
    		
    		offQuadri = new Z_Offerta__c(Id=richPrev.Offerte__r[0].Id);
    		offQuadri.Z_FeedbackCliente__c = (richPrev.Offerte__r[0].Z_Num_QMC__C>0? Cost.OFFERTA_FEEDBACK_ACQ_QMC : Cost.OFFERTA_FEEDBACK_ACQ_MATERIALE);	
    	}else
    		offQuadri = new Z_Offerta__c();
    }       
    
    public void CaricaOfferte(){
        
        try{
            
            listCustOff.clear();
            
            if(selStato==Cost.RP_STAGE_RICH_REVISIONE)
                for(Z_Offerta__c off: [Select Id, Name, Z_Motivo__c, Z_RevisioneComm__c 
                                       From Z_Offerta__c
                                       where Z_Richiesta_Preventivo__c=:richPrev.Id and 
                                             Z_Stato__c=:Cost.OFFERTA_STAGE_InOfferta
                                       for update])
                    listCustOff.add(new CustomOfferta(off));
             
             loadFeedbackCliente();
                        
        }catch(Exception e){
        
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }
        
    }   
    
    /*
    //13/12/2012:ABorsani: clona la richiesta preventivo
    public void ClonaRichPrev(){
        
        Z_RichiestaPreventivo__c origRichPrev = 
                    [Select Z_ViaCantiere__c, Z_TotaleCosti__c, Z_Studio_Progettazione__c, Z_Sistemi__c, 
                            Z_SettoreMercato__c, Z_RichiestaPreventivoOrig__c, Z_Region__c, Z_Referente__c, 
                            Z_ProvinciaCantiere__c, Z_Probabilita_Acquisizione__c, Z_PeriodoValidita__c, 
                            Z_Paese_Richiedente__c, Z_Oggetto__c, Z_Note_Generali__c, Z_NoteCliente__c, 
                            Z_NazioneCantiere__c, Z_MonoSistema__c, Z_ModPagamento__c, Z_Mercato__c, 
                            Z_Lingua_stampa_offerta__c, Z_Lavoro__c, Z_Installatore__c, Z_IVA__c, 
                            Z_GG_Riferimento__c, Z_Descrizione__c, Z_DescrizioneNorm__c, Z_Data_Richiesta__c, 
                            Z_Data_Prev_Acquisto_Materiali__c, Z_Commessa__c, Z_Cliente__c, Z_CittaCantiere__c, 
                            Z_CAPCantiere__c, Z_Assegna_preventivista__c, Z_App_TotPrezComm__c, 
                            OwnerId, Id,
                            (Select Id, OwnerId, Z_Code_Preventivazione__c, Z_Lavoro__c, 
                                Z_Listino__c, Z_Preventivista__c, Z_Region__c, Z_Richiesta_Preventivo__c, 
                                Z_Stato__c, Z_Tipo__c,  
                                Z_NoteCliente__c, Z_Trasporto__c, Z_Spedizione__c, Z_CostoTrasporto__c, 
                                Z_Note__c, Z_Sistemi__c, Z_Sopralluogo__c, Z_NoteSopralluogo__c, 
                                Z_EsecutoreSopralluogo__c, Z_Commissioning__c, Z_Installazione__c, 
                                Z_TemperaturaAmbiente__c, Z_Portata__c, Z_MaterialeConduttori__c, 
                                Z_FasePolo__c, Z_NeutroTerra__c, Z_Percentuale__c, Z_GradoProtezioneIP__c, 
                                Z_Applicazione__c, Z_CadutaTensione__c, Z_Quantita__c, Z_PotenzaServizioContinuo__c, 
                                Z_TensionePrimaria__c, Z_TensioneSecondaria__c, Z_Raffreddamento__c, Z_Tensione_CortoCircuito__c, 
                                Z_MaterialeAvvolgimenti__c, Z_GruppoVettoriale__c, Z_Frequenza__c, Z_AltitudineInstallazione__c, 
                                Z_RegolazioniTensione__c, Z_ClasseIsolamentoPrimario__c, Z_ClasseIsolamentoSecond__c, 
                                Z_PerditeVuoto__c, Z_PerditeCarico__c, Z_NoteCommissioningCliente__c, 
                                Z_TipoImballo__c, Z_CostoImballo__c, Z_StatoApprovazione__c, Z_NomeUnivoco__c,  
                                Z_DescrizioneRichiesta__c, Z_IndirizzoCantiere__c, 
                                Z_Richiedente__c, Z_DataConsegnaRichiesta__c, Z_CittaCantiere__c, Z_Motivo__c, 
                                Z_Elaborato__c 
                            From Offerte__r
                            where Z_Stato__c in (:Cost.OFFERTA_STAGE_ELABORATA, :Cost.OFFERTA_STAGE_RICH_REVISIONE)
                            )
                    From Z_RichiestaPreventivo__c];
        
        
        
    }*/
    
    public class CustomOfferta{
        
        public Z_Offerta__c off                     {get; set;}
        
        public String               selectedVal     {get; set;}
        public List<SelectOption>   listSelOpt      {get; set;}
        
        //public boolean                isCommerc       {get; set;}
        
        public CustomOfferta(Z_Offerta__c off){
            
            this.off        = off;
            
            listSelOpt      = new List<SelectOption>();
            listSelOpt.add(new SelectOption(Label.Revising_Tech,Label.Revising_Tech));
            listSelOpt.add(new SelectOption(Label.Revising_Comm,Label.Revising_Comm));
            listSelOpt.add(new SelectOption(Label.Excluding,Label.Excluding));
            selectedVal = Label.Revising_Tech;//Label.Revising;

            //isCommerc = false;
        }
    }
    
}