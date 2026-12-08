       identification division.
       program-id. ZMIO.
       environment division.
       input-output section.
       file-control.
           select story-file assign to dynamic story-path
               organization is line sequential
               file status is story-status.
           select optional save-file assign to dynamic save-path
               organization is sequential
               file status is save-status.
       data division.
       file section.
       fd story-file.
       01 story-row pic x(80).
       fd save-file.
       01 save-row pic x(80).
       working-storage section.
       01 story-status pic xx.
       01 save-status pic xx.
       01 story-path pic x(4096).
       01 save-path pic x(4096).
       linkage section.
       01 action-code pic x.
       01 io-buffer pic x(80).
       01 io-status pic xx.
       procedure division using action-code io-buffer io-status.
       host-io.
           move '00' to io-status
           evaluate action-code
               when 'L'
                   accept story-path from argument-value
                       on exception move spaces to story-path
                   end-accept
                   accept save-path from argument-value
                       on exception move 'zmachine.sav' to save-path
                   end-accept
                   if story-path = spaces
                       display 'Usage: zmachine story.hex [save-file]'
                       move '35' to io-status
                   else
                       open input story-file
                       move story-status to io-status
                   end-if
               when 'R'
                   read story-file
                   move story-status to io-status
                   move story-row to io-buffer
               when 'C'
                   close story-file
                   move story-status to io-status
               when 'A'
                   open extend save-file
                   if save-status = '05' move '00' to save-status
                   end-if
                   move save-status to io-status
               when 'B'
                   open input save-file
                   if save-status = '05'
                       close save-file
                       move '35' to save-status
                   end-if
                   move save-status to io-status
               when 'D'
                   move io-buffer to save-row
                   write save-row
                   move save-status to io-status
               when 'E'
                   read save-file
                   move save-status to io-status
                   move save-row to io-buffer
               when 'F'
                   close save-file
                   move save-status to io-status
               when '!' move 1 to return-code stop run
               when 'W' display function trim(io-buffer trailing)
               when 'U' display function trim(io-buffer(1:76) trailing)
               when 'I'
                   accept io-buffer
                       on exception move 'EX' to io-status
                   end-accept
           end-evaluate
           goback.
