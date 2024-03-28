public class selMailSegnalazContratto {

    public String    contractID {get; set;}
    public String    infoMSG { get; set; }
    public String    info {get; set;}
    public Boolean   errSelect {get; set;}
    
    public selMailSegnalazContratto (ApexPages.StandardController controller) {
        errSelect=false;
        infoMSG='';
        info='Seleziona in base alla tipologia di Mail desiderata';
        contractID = ApexPages.currentPage().getParameters().get('id'); 
    }
    
    public pagereference inviaMailGenerica() {
        return (new PageReference('/apex/invioMailContratto?id='+contractID));
    }

    public pagereference inviaMailScadenza() {
        return (new PageReference('/apex/invioMailContratto?id='+contractID+'&type=SCADENZA'));
    }
    
    public pagereference inviaMailScaduto() {
        return (new PageReference('/apex/invioMailContratto?id='+contractID+'&type=SCADUTO'));
    }
    
    public pagereference inviaMailRinnovo() {
        return (new PageReference('/apex/invioMailContratto?id='+contractID+'&type=RINNOVO'));
    }
    
    public pagereference inviaMailRinnovato() {
        return (new PageReference('/apex/invioMailContratto?id='+contractID+'&type=RINNOVATO'));
    }
    
    public Pagereference cancel() {
        Pagereference pageCS = new Pagereference('/' + contractID);
        return pageCS;
    }    
}