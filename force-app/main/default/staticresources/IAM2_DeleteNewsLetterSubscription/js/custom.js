// Custom JS

// Setting autofocus to the first input element of each form

$(document).ready(function () {
    $('form:first *:input:not([type="hidden"]):not([type="radio"]):not([disabled]):first').focus();
});

// Modals (customizing Bootstrap's)

$('.modal').on('show.bs.modal', function () {
    $('.modal .modal-body').css('max-height', $(window).height() * 0.7);
});

(function ($) {
    $(window).load(function () {
        $(".modal-body").mCustomScrollbar({
            axis: "y",
            theme: "inset"
        });
    });
})(jQuery);

// Form validation states 
// http://getbootstrap.com/css/#forms-control-validation

var validationIcon = '<span class="glyphicon glyphicon-ok form-control-feedback"><span class="sr-only">OK</span></span>';
var errorIcon = '<span class="glyphicon glyphicon-remove form-control-feedback"><span class="sr-only">Error</span></span>';

function checkPasswordMatch() {
    var password = $(".newPwd").val();
    var confirmPassword = $(".newPwdRepeat").val();

    $('.pwd-match').next('.form-control-feedback').remove();
    $('.pwd-match').next('.text-danger').remove();

    if (password != confirmPassword) {
        //alert('the passwords didn\'t match!');
        $('.pwd-match').parent().removeClass('has-success');
        $('.pwd-match').parent().addClass('has-error');
        $(errorIcon + '<small class="text-danger"><strong>Le due password non corrispondono.</strong></small>').insertAfter('#newPwdRepeat');
    }
    else {
        //alert('the passwords match!');
        $('.pwd-match').parent().removeClass('has-error');
        $('.pwd-match').parent().addClass('has-success');
        $(validationIcon).insertAfter('#newPwdRepeat');
    }
}

function isValidEmailAddress(emailAddress) {
    'use strict';
    var pattern = /^((([a-z]|\d|[!#\$%&'\*\+\-\/=\?\^_`{\|}~]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])+(\.([a-z]|\d|[!#\$%&'\*\+\-\/=\?\^_`{\|}~]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])+)*)|((\x22)((((\x20|\x09)*(\x0d\x0a))?(\x20|\x09)+)?(([\x01-\x08\x0b\x0c\x0e-\x1f\x7f]|\x21|[\x23-\x5b]|[\x5d-\x7e]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])|(\\([\x01-\x09\x0b\x0c\x0d-\x7f]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF]))))*(((\x20|\x09)*(\x0d\x0a))?(\x20|\x09)+)?(\x22)))@((([a-z]|\d|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])|(([a-z]|\d|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])([a-z]|\d|-|\.|_|~|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])*([a-z]|\d|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])))\.)+(([a-z]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])|(([a-z]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])([a-z]|\d|-|\.|_|~|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])*([a-z]|[\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF])))\.?$/i;
    return pattern.test(emailAddress);
}

$(document).ready(function () {
    'use strict';

    // Checking validity of email address
    $('#example-form button[type="submit"]').click(function (e) {
        e.preventDefault();

        //var validForm = 0;
        var inputToValidate = $('#registerInputEmail');

        if (isValidEmailAddress($(inputToValidate).val())) {
            $(inputToValidate).parent().removeClass('has-error');
            $(inputToValidate).parent().addClass('has-success');
            $(inputToValidate).next('.form-control-feedback').remove();
            $(validationIcon).insertAfter(inputToValidate);
            // validForm++;
        }
        else {
            $(inputToValidate).parent().removeClass('has-success');
            $(inputToValidate).parent().addClass('has-error');
            $(inputToValidate).next('.form-control-feedback').remove();
            $(errorIcon).insertAfter(inputToValidate);
        }

    });

});
