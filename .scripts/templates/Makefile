# C++ static library + optional executable template
#
# 1. List your sources in FILES_SRCS.
# 2. Optional: set EXECUTABLE to also link a binary from the same objects.

CXX      = g++
CXXFLAGS = -Wall -Wextra -Werror -std=c++17 -Iincludes

ROOT_NAME ?= 
NAME      = $(ROOT_NAME).a
HEADER    = includes/$(ROOT_NAME).h

SRC_DIR   = src
OBJ_DIR   = objs

# List your .cpp files here, e.g.:
# FILES_SRCS = src/main.cpp src/utils.cpp
FILES_SRCS =

FILES_OBJS = $(FILES_SRCS:$(SRC_DIR)/%.cpp=$(OBJ_DIR)/%.o)

# Optional: leave empty to build only the library
EXECUTABLE =

all: $(NAME)
ifdef EXECUTABLE
all: $(EXECUTABLE)
endif

$(NAME): $(FILES_OBJS)
	ar rcs $(NAME) $(FILES_OBJS)

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.cpp $(HEADER)
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -c $< -o $@

ifdef EXECUTABLE
$(EXECUTABLE): $(FILES_OBJS)
	$(CXX) -o $(EXECUTABLE) $(FILES_OBJS)
endif

clean:
	rm -f $(FILES_OBJS)

fclean: clean
	rm -f $(NAME) $(EXECUTABLE)
	rm -rf $(OBJ_DIR)

re: fclean all

.PHONY: all clean fclean re
