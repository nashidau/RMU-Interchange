


local icons = {}

icons.frame = "frame-1024.png"
icons.background = "lightningbg.jpeg"

--[[
icons.imagesize ="1024x1024";
icons.framesize = "920x920";
icons.textarea = "800x800";
icons.textborder = 10;
--]]

--[[
icons.imagesize ="140x140";
icons.framesize = "124x124";
icons.textarea = "110x110";
icons.textborder = 6
--]]

icons.imagesize ="280x280";
icons.framesize = "250x250";
icons.textarea = "170x170";
icons.textborder = 8




icons.cmdBaseimage = string.format("magick -size %s xc:transparent ", icons.imagesize);
icons.cmdBackground = string.format([[\( %s -resize %s\! \) -gravity Center -composite ]],
			icons.background, icons.framesize);
icons.cmdFrame = string.format([[\( %s \) -scale %s -composite]], icons.frame, icons.imagesize);

function icons.makeTextIcon(name, out, bg, frame)
    local cmdlist = {}
    local cmdBaseimage = string.format("magick -size %s xc:transparent ", icons.imagesize);
    local cmdBackground = string.format([[\( %s -resize %s\! \) -gravity Center -composite ]],
			bg or icons.background, icons.framesize);
    local cmdFrame = string.format([[\( %s \) -scale %s -composite]], frame or icons.frame, icons.imagesize);
    table.insert(cmdlist, cmdBaseimage);
    table.insert(cmdlist, cmdBackground);
    -- Now render the text
    table.insert(cmdlist, string.format([[\( -font PragRoman -gravity Center -stroke black -strokewidth %d -fill black -background none  -size %s caption:'%s' \) -gravity Center -composite]], icons.textborder, icons.textarea, name))
    table.insert(cmdlist, string.format([[\( -font PragRoman -gravity Center -fill white -strokewidth 0  -stroke white -background none  -size %s caption:'%s' \) -gravity Center -composite]], icons.textarea, name))
    table.insert(cmdlist, cmdFrame);
    table.insert(cmdlist, "-depth 8")
    table.insert(cmdlist, out);

    print(table.concat(cmdlist, " "));
    os.execute(table.concat(cmdlist, " "));

end

function icons.makeImageIcon(filename, x, y, w, h, out, bg, frame)
    local cmdlist = {}
    local cmdBaseimage = string.format("magick -size %s xc:transparent ", icons.imagesize);
    local cmdBackground = string.format([[\( %s -resize %s\! \) -gravity Center -composite ]],
			bg or icons.background, icons.framesize);
    local cmdFrame = string.format([[\( %s \) -scale %s -composite]], frame or icons.frame, icons.imagesize);
    local cmdImage = string.format([["%s" -crop %dx%d+%d+%d -resize %s ]], filename, w, h, x, y,
	    icons.framesize)

    table.insert(cmdlist, cmdBaseimage);
    table.insert(cmdlist, cmdBackground);
    table.insert(cmdlist, cmdImage);
    -- Now render the text

    --table.insert(cmdlist, string.format([[\( -font PragRoman -gravity Center -stroke black -strokewidth %d -fill black -background none  -size %s caption:'%s' \) -gravity Center -composite]], icons.textborder, icons.textarea, name))
    --table.insert(cmdlist, string.format([[\( -font PragRoman -gravity Center -fill white -strokewidth 0  -stroke white -background none  -size %s caption:'%s' \) -gravity Center -composite]], icons.textarea, name))
    table.insert(cmdlist, cmdFrame);
    table.insert(cmdlist, "-depth 8")
    table.insert(cmdlist, out);

    print(table.concat(cmdlist, " "));
    os.execute(table.concat(cmdlist, " "));

end



return icons;



--[[
# We want a final of 1024x1024
# 	The middle of the frame is ~920x920 (FSZ)
# 


FRAMEORIG=Frame_graphic_b_01.png
FRAME=frame-1024.png
# BG=photos_2018_4_26_fst_storm-sky-red-lightning.jpg
BG=background.png
SRC=woman.jpg
TOKEN=token.png
FSZ=920x920
INSZ=800x800
SZ=1024x1024

#  So we take a background image, resize it to 920x920 -> background.png
#  Then we overlay the main image (src) -> token.png
#  Then overlay the frame + token to create out.png


.PHONY: all
all:
	magick ${BG} \
		${SRC} -colorspace RGB -resize ${FSZ} -geometry ${FSZ} -gravity Center \
			-compose over -composite  out.png
		#${FRAME}  -resize ${SZ} -gravity Center -compose over -composite out.png

${FRAME}: ${FRAMEORIG}
	magick ${FRAMEORIG} -resize ${SZ} ${FRAME}


transparent.png:
	convert -size ${SZ} canvas:transparent transparent.png

token.png:
	magick ${BG} ${SRC} -resize ${FSZ} -geometry ${FSZ} -gravity Center \
			-compose over -composite  token.png


out.png: ${TOKEN} ${FRAME}
	magick ${TOKEN} ${FRAME} -gravity Center \
		-compose over -composite out.png


#magick -size 100x100 xc:skyblue \
 #         balloon.gif  -geometry  +5+10  -composite \
  #        medical.gif  -geometry +35+30  -composite \
   #       present.gif  -geometry +62+50  -composite \
    #      shading.gif  -geometry +10+55  -composite \
    # compose.gif


o2.png:
	magick -size ${SZ} xc:transparent \
		xc:skyblue -geometry 920x920+52+52 -composite \
		woman.jpg -geometry 920x920+52+52 -gravity Center \
		o2.png

on.png:
	magick -size ${SZ} xc:skyblue \
          \( woman.jpg -resize 920x920 \) -gravity Center  -composite \
          \( ${FRAME}                  \) -geometry +0+0  -composite \
	  out.png


text.png:
	magick -size ${SZ} xc:skyblue \
	  \( -font PragRoman -gravity Center -size ${INSZ} caption:'Land Drake, Old' \) \
	  		-gravity Center -composite \
          \( ${FRAME}                  \) -geometry +0+0  -composite \
	  text.png

demontoken.png:
	magick -size ${SZ} xc:transparent \
	  \( xc:skyblue -resize 920x920 \) -gravity Center -composite \
          \( 149-demonic-sprit.png -resize 920x920  \) -gravity Center  -composite \
          \( ${FRAME}                  \) -geometry +0+0  -composite \
	  demontoken.png


texttoken.png:
	magick -size ${SZ} xc:transparent \
	  \( xc:skyblue -resize 920x920 \) -gravity Center -composite \
	  \( -font PragRoman -gravity Center  caption:'Land Drake, Old' \) \
          \( ${FRAME}                  \) -geometry +0+0  -composite \
	  texttoken.png

--]]

-- vim: set sw=4 sts=4 : --
