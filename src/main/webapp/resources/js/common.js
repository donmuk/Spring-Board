(function () {
    'use strict';

    document.addEventListener('DOMContentLoaded', function () {
        document.querySelectorAll('form[data-common-form]').forEach(function (form) {
            form.addEventListener('submit', function (event) {
                var message = form.getAttribute('data-confirm');
                if (message && !window.confirm(message)) {
                    event.preventDefault();
                    return;
                }
                if (!form.checkValidity()) return;

                var button = form.querySelector('[data-submit-button]');
                if (button) {
                    button.disabled = true;
                    button.textContent = button.getAttribute('data-submit-label') || '처리 중...';
                }
            });
        });

        document.querySelectorAll('[data-file-add]').forEach(function (addButton) {
            var target = document.querySelector(addButton.getAttribute('data-file-target'));
            var fileIndex = 0;
            if (!target) return;
            addButton.addEventListener('click', function () {
                var row = document.createElement('div');
                var input = document.createElement('input');
                var removeButton = document.createElement('button');
                row.className = 'file-row';
                input.type = 'file';
                input.name = 'file_' + fileIndex++;
                input.setAttribute('aria-label', '첨부파일 선택');
                removeButton.type = 'button';
                removeButton.className = 'button button--small';
                removeButton.textContent = '삭제';
                removeButton.addEventListener('click', function () { row.remove(); });
                row.appendChild(input);
                row.appendChild(removeButton);
                target.appendChild(row);
            });
        });

        document.querySelectorAll('[data-existing-file-remove]').forEach(function (button) {
            button.addEventListener('click', function () {
                var row = button.closest('.existing-file');
                var target = document.querySelector(button.getAttribute('data-delete-target'));
                if (!row || !target) return;
                [['fileNoDel[]', row.dataset.fileNo], ['fileNameDel[]', row.dataset.fileName]].forEach(function (item) {
                    var input = document.createElement('input');
                    input.type = 'hidden';
                    input.name = item[0];
                    input.value = item[1];
                    target.appendChild(input);
                });
                row.remove();
            });
        });
    });
}());
